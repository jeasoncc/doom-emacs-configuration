#!/usr/bin/env node

/**
 * Automated Mermaid to Excalidraw PNG converter
 * Opens Excalidraw in headless browser, converts Mermaid, and saves PNG
 * Usage: node mermaid-to-excalidraw-auto.js <input.mmd> <output.png>
 */

const fs = require('fs');
const puppeteer = require('puppeteer');

// Helper function for delays
const delay = (ms) => new Promise(resolve => setTimeout(resolve, ms));

async function convertMermaidToExcalidrawPNG(inputFile, outputFile) {
  let browser;
  try {
    const mermaidCode = fs.readFileSync(inputFile, 'utf8').trim();
    
    console.error('Starting automated Mermaid to Excalidraw conversion...');
    console.error('Input:', inputFile);
    console.error('Output:', outputFile);
    
    // Launch headless browser
    console.error('Launching headless browser...');
    browser = await puppeteer.launch({
      headless: 'new',
      args: [
        '--no-sandbox',
        '--disable-setuid-sandbox',
        '--disable-dev-shm-usage',
        '--disable-gpu'
      ]
    });
    
    const page = await browser.newPage();
    
    // Set larger viewport for better quality
    await page.setViewport({
      width: 1920,
      height: 1080,
      deviceScaleFactor: 2
    });
    
    console.error('Loading Excalidraw...');
    
    // Navigate to Excalidraw
    await page.goto('https://excalidraw.com/', {
      waitUntil: 'networkidle2',
      timeout: 60000
    });
    
    // Wait for page to fully load
    await delay(3000);
    
    console.error('Injecting Mermaid code...');
    
    // Close any welcome dialogs
    await page.keyboard.press('Escape');
    await delay(500);
    
    // Inject Mermaid code via clipboard paste event
    await page.evaluate((code) => {
      const dataTransfer = new DataTransfer();
      dataTransfer.setData('text/plain', code);
      const pasteEvent = new ClipboardEvent('paste', {
        clipboardData: dataTransfer,
        bubbles: true,
        cancelable: true
      });
      document.dispatchEvent(pasteEvent);
    }, mermaidCode);
    
    // Wait for conversion
    console.error('Waiting for conversion to complete...');
    await delay(5000);
    
    // Find the canvas and take screenshot
    console.error('Capturing diagram...');
    
    const canvas = await page.$('canvas.excalidraw__canvas');
    if (!canvas) {
      throw new Error('Canvas not found - conversion may have failed');
    }
    
    // Get canvas bounding box
    const boundingBox = await canvas.boundingBox();
    
    if (!boundingBox) {
      throw new Error('Could not get canvas dimensions');
    }
    
    // Take screenshot of the canvas area
    await page.screenshot({
      path: outputFile,
      clip: {
        x: boundingBox.x,
        y: boundingBox.y,
        width: boundingBox.width,
        height: boundingBox.height
      }
    });
    
    console.error('✓ Conversion successful!');
    console.error('Saved to:', outputFile);
    
  } catch (error) {
    console.error('✗ Conversion failed:', error.message);
    console.error('Stack:', error.stack);
    process.exit(1);
  } finally {
    if (browser) {
      await browser.close();
    }
  }
}

// Main
if (process.argv.length < 4) {
  console.error('Usage: node mermaid-to-excalidraw-auto.js <input.mmd> <output.png>');
  process.exit(1);
}

const inputFile = process.argv[2];
const outputFile = process.argv[3];

if (!fs.existsSync(inputFile)) {
  console.error('Error: Input file does not exist:', inputFile);
  process.exit(1);
}

convertMermaidToExcalidrawPNG(inputFile, outputFile);
