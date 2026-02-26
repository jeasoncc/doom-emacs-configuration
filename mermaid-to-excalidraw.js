#!/usr/bin/env node

/**
 * Simple Mermaid to Excalidraw helper
 * Opens Excalidraw with Mermaid code ready to import
 * Usage: node mermaid-to-excalidraw.js <input.mmd>
 */

const fs = require('fs');

function openInExcalidraw(inputFile) {
  try {
    // Read Mermaid code from input file
    const mermaidCode = fs.readFileSync(inputFile, 'utf8');
    
    console.log('Preparing Mermaid code for Excalidraw...');
    console.log('Input:', inputFile);
    
    // Save to a well-known location
    const outputDir = process.env.HOME + '/org-roam/mermaid/';
    if (!fs.existsSync(outputDir)) {
      fs.mkdirSync(outputDir, { recursive: true });
    }
    
    const timestamp = new Date().toISOString().replace(/[:.]/g, '-').slice(0, -5);
    const outputFile = outputDir + 'diagram-' + timestamp + '.mmd';
    
    fs.writeFileSync(outputFile, mermaidCode, 'utf8');
    
    console.log('✓ Mermaid code saved to:', outputFile);
    console.log('');
    console.log('To convert to Excalidraw:');
    console.log('1. Visit: https://excalidraw.com');
    console.log('2. Click the menu (☰) → "Mermaid to Excalidraw"');
    console.log('3. Paste the Mermaid code');
    console.log('');
    console.log('Or use the direct link:');
    console.log('https://excalidraw.com/#mermaid');
    console.log('');
    console.log('Mermaid code:');
    console.log('---');
    console.log(mermaidCode);
    console.log('---');
    
  } catch (error) {
    console.error('✗ Error:', error.message);
    process.exit(1);
  }
}

// Main
if (process.argv.length < 3) {
  console.error('Usage: node mermaid-to-excalidraw.js <input.mmd>');
  process.exit(1);
}

const inputFile = process.argv[2];

if (!fs.existsSync(inputFile)) {
  console.error('Error: Input file does not exist:', inputFile);
  process.exit(1);
}

openInExcalidraw(inputFile);
