#!/usr/bin/env node

/**
 * Mermaid to Excalidraw PNG converter using Puppeteer
 * Usage: node mermaid-to-excalidraw-png.js <input.mmd> <output.png>
 */

const fs = require('fs');
const puppeteer = require('puppeteer');

async function convertMermaidToExcalidrawPNG(inputFile, outputFile) {
  let browser;
  try {
    // Read Mermaid code from input file
    const mermaidCode = fs.readFileSync(inputFile, 'utf8').trim();
    
    console.log('Converting Mermaid to Excalidraw PNG...');
    console.log('Input:', inputFile);
    console.log('Output:', outputFile);
    
    // Launch browser
    console.log('Launching browser...');
    browser = await puppeteer.launch({
      headless: 'new',
      args: ['--no-sandbox', '--disable-setuid-sandbox']
    });
    
    const page = await browser.newPage();
    
    // Set viewport for better quality
    await page.setViewport({
      width: 1920,
      height: 1080,
      deviceScaleFactor: 2
    });
    
    console.log('Loading Excalidraw...');
    
    // Navigate to Excalidraw
    await page.goto('https://excalidraw.com/', {
      waitUntil: 'networkidle0',
      timeout: 60000
    });
    
    // Wait for page to be ready
    await page.waitForTimeout(3000);
    
    console.log('Injecting Mermaid code...');
    
    // Inject Mermaid code and trigger conversion
    await page.evaluate((code) => {
      // Find the textarea or input for Mermaid
      const event = new ClipboardEvent('paste', {
        clipboardData: new DataTransfer()
      });
      event.clipboardData.setData('text/plain', code);
      document.dispatchEvent(event);
    }, mermaidCode);
    
    // Wait for conversion to complete
    console.log('Waiting for conversion...');
    await page.waitForTimeout(5000);
    
    // Export as PNG
    console.log('Exporting as PNG...');
    
    // Find the canvas element
    const canvas = await page.$('canvas');
    if (!canvas) {
      throw new Error('Canvas not found');
    }
    
    // Take screenshot of the canvas
    await canvas.screenshot({
      path: outputFile,
      omitBackground: true
    });
    
    console.log('✓ Conversion successful!');
    console.log('Output saved to:', outputFile);
    
  } catch (error) {
    console.error('✗ Conversion failed:', error.message);
    process.exit(1);
  } finally {
    if (browser) {
      await browser.close();
    }
  }
}

// Main
if (process.argv.length < 4) {
  console.error('Usage: node mermaid-to-excalidraw-png.js <input.mmd> <output.png>');
  process.exit(1);
}

const inputFile = process.argv[2];
const outputFile = process.argv[3];

if (!fs.existsSync(inputFile)) {
  console.error('Error: Input file does not exist:', inputFile);
  process.exit(1);
}

convertMermaidToExcalidrawPNG(inputFile, outputFile);
