#!/usr/bin/env node

/**
 * Mermaid to Excalidraw Bridge - 使用官方包
 * Usage: node mermaid-to-excalidraw-bridge.js <input.mmd> <output.png>
 * 
 * 使用 Puppeteer + 官方 @excalidraw/mermaid-to-excalidraw 包
 */

const fs = require('fs');
const { spawnSync } = require('child_process');
const path = require('path');

const CONVERTER_PATH = path.join(process.env.HOME, 'Projects/tools/excalidraw-tools/mermaid-puppeteer.js');

async function convertMermaidToExcalidraw(inputFile, outputFile) {
  try {
    const mermaidCode = fs.readFileSync(inputFile, 'utf8').trim();
    
    console.error('🔄 Converting Mermaid to Excalidraw (Official Package)...');
    console.error('📝 Input:', inputFile);
    console.error('🖼️  Output:', outputFile);
    console.error('');
    
    // Create temp SVG file
    const tempSVG = '/tmp/excalidraw-temp.svg';
    
    console.error('Step 1: Using official @excalidraw/mermaid-to-excalidraw...');
    
    // Call the improved mermaid-converter.js
    const result = spawnSync('node', [CONVERTER_PATH, inputFile, tempSVG], {
      stdio: 'inherit',
      encoding: 'utf8'
    });
    
    if (result.status !== 0) {
      throw new Error(`Converter failed with exit code ${result.status}`);
    }
    
    // Check if SVG was created
    if (!fs.existsSync(tempSVG)) {
      throw new Error('SVG file was not created');
    }
    
    console.error('');
    console.error('Step 2: Converting SVG to high-resolution PNG...');
    
    // 使用 Inkscape 替代 rsvg-convert，字体支持更好
    const convertResult = spawnSync('inkscape', [
      tempSVG,
      '--export-type=png',
      '--export-width=2400',
      `--export-filename=${outputFile}`
    ], { stdio: 'inherit' });
    
    if (convertResult.status !== 0) {
      throw new Error('SVG to PNG conversion failed');
    }
    
    // Clean up temp file
    fs.unlinkSync(tempSVG);
    
    console.error('');
    console.error('✅ Conversion successful!');
    console.error('📁 Saved to:', outputFile);
    
    const stats = fs.statSync(outputFile);
    console.error(`📊 File size: ${(stats.size / 1024).toFixed(2)} KB`);
    console.error('');
    
  } catch (error) {
    console.error('');
    console.error('❌ Conversion failed:', error.message);
    process.exit(1);
  }
}

// Main
if (process.argv.length < 4) {
  console.error('Usage: node mermaid-to-excalidraw-bridge.js <input.mmd> <output.png>');
  process.exit(1);
}

const inputFile = process.argv[2];
const outputFile = process.argv[3];

if (!fs.existsSync(inputFile)) {
  console.error('Error: Input file does not exist:', inputFile);
  process.exit(1);
}

convertMermaidToExcalidraw(inputFile, outputFile);
