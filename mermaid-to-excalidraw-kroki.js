#!/usr/bin/env node

/**
 * Precise Mermaid to Excalidraw PNG converter using Kroki
 * Flow: Mermaid → Excalidraw JSON → Kroki SVG → PNG
 * Usage: node mermaid-to-excalidraw-kroki.js <input.mmd> <output.png>
 */

const fs = require('fs');
const { execSync } = require('child_process');
const { parseMermaidToExcalidraw } = require('@excalidraw/mermaid-to-excalidraw');
const { JSDOM } = require('jsdom');
const DOMPurify = require('dompurify');

// Setup DOM environment for mermaid
const window = new JSDOM('').window;
global.window = window;
global.document = window.document;
global.DOMPurify = DOMPurify(window);

const KROKI_URL = 'http://localhost:8001';

async function convertMermaidToExcalidrawPNG(inputFile, outputFile) {
  try {
    const mermaidCode = fs.readFileSync(inputFile, 'utf8').trim();
    
    console.error('Converting Mermaid to Excalidraw PNG using Kroki...');
    console.error('Input:', inputFile);
    console.error('Output:', outputFile);
    
    console.error('Step 1: Converting Mermaid to Excalidraw JSON...');
    
    // Convert Mermaid to Excalidraw elements
    const { elements, files } = await parseMermaidToExcalidraw(mermaidCode, {
      fontSize: 16,
    });
    
    console.error(`Step 2: Generated ${elements.length} Excalidraw elements`);
    
    // Create Excalidraw JSON
    const excalidrawData = {
      type: 'excalidraw',
      version: 2,
      source: 'mermaid-to-excalidraw',
      elements: elements,
      appState: {
        viewBackgroundColor: '#ffffff',
      },
      files: files || {},
    };
    
    const excalidrawJSON = JSON.stringify(excalidrawData);
    
    console.error('Step 3: Sending to Kroki for SVG conversion...');
    
    // Save JSON to temp file
    const tempJSON = '/tmp/excalidraw-temp.json';
    fs.writeFileSync(tempJSON, excalidrawJSON);
    
    // Convert to SVG using Kroki
    const tempSVG = '/tmp/excalidraw-temp.svg';
    execSync(`curl -s -X POST ${KROKI_URL}/excalidraw/svg -d @${tempJSON} -o ${tempSVG}`);
    
    // Check if SVG was created successfully
    if (!fs.existsSync(tempSVG) || fs.statSync(tempSVG).size === 0) {
      throw new Error('Failed to generate SVG from Kroki');
    }
    
    console.error('Step 4: Converting SVG to PNG...');
    
    // Convert SVG to PNG using rsvg-convert (best quality)
    execSync(`rsvg-convert -w 2000 -b white ${tempSVG} -o ${outputFile}`);
    
    // Clean up temp files
    fs.unlinkSync(tempJSON);
    fs.unlinkSync(tempSVG);
    
    console.error('✓ Conversion successful!');
    console.error('Saved to:', outputFile);
    
    const stats = fs.statSync(outputFile);
    console.error(`File size: ${(stats.size / 1024).toFixed(2)} KB`);
    
  } catch (error) {
    console.error('✗ Conversion failed:', error.message);
    console.error('Stack:', error.stack);
    process.exit(1);
  }
}

// Main
if (process.argv.length < 4) {
  console.error('Usage: node mermaid-to-excalidraw-kroki.js <input.mmd> <output.png>');
  process.exit(1);
}

const inputFile = process.argv[2];
const outputFile = process.argv[3];

if (!fs.existsSync(inputFile)) {
  console.error('Error: Input file does not exist:', inputFile);
  process.exit(1);
}

convertMermaidToExcalidrawPNG(inputFile, outputFile);
