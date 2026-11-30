// Frame2web — the plugin side (runs in Figma's sandbox).
//
// The form lives in ui.html; this part reads the open file, keeps the
// settings and opens links in the browser. Nothing is sent from here:
// ui.html uploads the export to gomc.dev only when the user clicks Generate.
//
// What is exported (exportFile): every top-level node of every page as the
// JSON of the Figma REST API (exportAsync JSON_REST_V1), put together into
// the shape of GET /v1/files/:key?geometry=paths, plus the bytes of the
// image fills it uses. So gomc.dev needs neither the link of the file nor
// a Figma access token, and makes no request to Figma.

const STORE = 'gomc-settings';
// nodes whose outline gomc.dev draws from the text, not from geometry
const NO_GEOMETRY = new Set(['TEXT']);

figma.showUI(__html__, {width: 360, height: 600, themeColors: true, title: 'Frame2web — design to website'});

(async () => {
    let saved = {};
    try {
        saved = (await figma.clientStorage.getAsync(STORE)) || {};
    } catch (e) { /* first run */
    }
    figma.ui.postMessage({
        type: 'init',
        fileName: figma.root.name,
        pages: figma.root.children.length,
        saved,
    });
})();

figma.ui.onmessage = async (msg) => {
    switch (msg.type) {
        case 'save':          // remember the form on this computer
            await figma.clientStorage.setAsync(STORE, msg.settings);
            break;
        case 'export':
            try {
                figma.ui.postMessage(Object.assign({type: 'exported'}, await exportFile()));
            } catch (err) {
                figma.ui.postMessage({type: 'export-error', text: String(err && err.message || err)});
            }
            break;
        case 'open':
            figma.openExternal(msg.url);
            break;
        case 'notify':
            figma.notify(msg.text, {error: !!msg.error, timeout: msg.error ? 6000 : 3000});
            break;
        case 'resize':
            figma.ui.resize(360, Math.max(420, Math.min(900, msg.height | 0)));
            break;
        case 'close':
            figma.closePlugin();
            break;
    }
};

const progress = (text) => figma.ui.postMessage({type: 'progress', text});

// exportFile: {json, images: [{ref, bytes}], warnings: [string]}
async function exportFile() {
    const canvases = [];
    const components = {};
    const componentSets = {};
    const styles = {};
    const refs = new Set();
    const warnings = [];
    const pages = figma.root.children;

    for (const [i, page] of pages.entries()) {
        progress(`Reading page ${i + 1} of ${pages.length}: ${page.name}`);
        await page.loadAsync();      // documentAccess: dynamic-page
        const children = [];
        for (const node of page.children) {
            let rest;
            try {
                rest = await node.exportAsync({format: 'JSON_REST_V1'});
            } catch (err) {
                warnings.push(`"${node.name}" on page "${page.name}" was skipped: ${err && err.message || err}`);
                continue;
            }
            completeGeometry(rest.document, node);
            collectImages(rest.document, refs);
            children.push(rest.document);
            Object.assign(components, rest.components);
            Object.assign(componentSets, rest.componentSets);
            Object.assign(styles, rest.styles);
        }
        canvases.push(canvasOf(page, children));
    }

    const images = [];
    let n = 0;
    for (const ref of refs) {
        progress(`Reading images: ${++n} of ${refs.size}`);
        const image = figma.getImageByHash(ref);
        if (!image) {
            warnings.push(`An image (${ref}) is not in this file: a placeholder is drawn instead`);
            continue;
        }
        try {
            images.push({ref, bytes: await image.getBytesAsync()});
        } catch (err) {
            warnings.push(`An image (${ref}) cannot be read: ${err && err.message || err}`);
        }
    }

    const file = {
        name: figma.root.name,
        document: {id: '0:0', name: 'Document', type: 'DOCUMENT', children: canvases},
        components,
        componentSets,
        styles,
        schemaVersion: 0,
    };
    return {json: JSON.stringify(file), images, warnings};
}

// the page as the REST API gives it: a CANVAS
function canvasOf(page, children) {
    const canvas = {id: page.id, name: page.name, type: 'CANVAS', children};
    const bg = (page.backgrounds || []).find((p) => p.type === 'SOLID' && p.visible !== false);
    if (bg) {
        canvas.backgroundColor = {r: bg.color.r, g: bg.color.g, b: bg.color.b, a: bg.opacity === undefined ? 1 : bg.opacity};
    }
    const flows = page.flowStartingPoints || [];
    canvas.flowStartingPoints = flows.map((f) => ({nodeId: f.nodeId, name: f.name}));
    // the first flow starts the prototype: its frame becomes index.html
    canvas.prototypeStartNodeID = flows.length ? flows[0].nodeId : null;
    return canvas;
}

// completeGeometry adds what the REST API gives only with ?geometry=paths
// (fillGeometry, strokeGeometry, relativeTransform, size) and the export may
// lack; rest and node are the same node, walked together by id.
function completeGeometry(rest, node) {
    if (!rest || !node) return;
    if (!NO_GEOMETRY.has(rest.type)) {
        if (!rest.fillGeometry) {
            const paths = vectorPaths(node, 'fillGeometry');
            if (paths) rest.fillGeometry = paths;
        }
        if (!rest.strokeGeometry) {
            const paths = vectorPaths(node, 'strokeGeometry');
            if (paths) rest.strokeGeometry = paths;
        }
    }
    if (!rest.relativeTransform && 'relativeTransform' in node) {
        rest.relativeTransform = node.relativeTransform.map((row) => row.slice());
    }
    if (!rest.size && 'width' in node) {
        rest.size = {x: node.width, y: node.height};
    }

    if (!Array.isArray(rest.children) || !('children' in node)) return;
    const byId = new Map(node.children.map((child) => [child.id, child]));
    for (const child of rest.children) {
        completeGeometry(child, byId.get(child.id));
    }
}

// the VectorPaths of the Plugin API as the REST API writes them
function vectorPaths(node, key) {
    if (!(key in node)) return null;
    try {
        const paths = node[key];
        return Array.isArray(paths) ? paths.map((p) => ({path: p.data, windingRule: p.windingRule})) : null;
    } catch (e) {   // some nodes have no geometry to give
        return null;
    }
}

// collectImages: the imageRef of every image fill, stroke and background
function collectImages(rest, refs) {
    for (const key of ['fills', 'strokes', 'background']) {
        for (const paint of rest[key] || []) {
            if (paint && paint.type === 'IMAGE' && paint.imageRef) refs.add(paint.imageRef);
        }
    }
    for (const child of rest.children || []) {
        collectImages(child, refs);
    }
}
