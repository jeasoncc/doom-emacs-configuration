#!/usr/bin/env node

/**
 * Precise Mermaid to Excalidraw PNG using official export API
 * Usage: node mermaid-to-excalidraw-precise-export.js <input.mmd> <output.png>
 */

const fs = require('fs');
const puppeteer = require('puppeteer');

const delay = (ms) => new Promise(resolve => setTimeout(resolve, ms));

async function convertMermaidToExcalidrawPNG(inputFile, outputFile) {
  let browser;
  try {
    const mermaidCode = fs.readFileSync(inputFile, 'utf8').trim();
    
    console.error('Converting Mermaid to Excalidraw using export API...');
    console.error('Input:', inputFile);
    console.error('Output:', outputFile);
    
    console.error('Step 1: Launching headless browser...');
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
    await page.setViewport({ width: 1920, height: 1080 });
    
    console.error('Step 2: Loading Excalidraw...');
    await page.goto('https://excalidraw.com/', {
      waitUntil: 'networkidle2',
      timeout: 60000
    });
    
    await delay(3000);
    
    console.error('Step 3: Injecting Mermaid code...');
    
    // Close dialogs
    await page.keyboard.press('Escape');
    await delay(500);
    
    // Paste Mermaid code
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
    
    console.error('Step 4: Waiting for conversion...');
    await delay(5000);
    
    console.error('Step 5: Exporting using Excalidraw API...');
    
    // Use Excalidraw's export to blob functionality
    const imageBase64 = await page.evaluate(async () => {
      // Wait for Excalidraw to be ready
      await new Promise(resolve => setTimeout(resolve, 1000));
      
      // Try to find export button and trigger export
      // Method 1: Use keyboard shortcut
      const event = new KeyboardEvent('keydown', {
        key: 'e',
        code: 'KeyE',
        ctrlKey: true,
        shiftKey: true,
        bubbles: true
      });
      document.dispatchEvent(event);
      
      await new Promise(resolve => setTimeout(resolve, 500));
      
      // Method 2: Try to access canvas and export manually
      const canvas = document.querySelector('canvas.excalidraw__canvas');
      if (canvas) {
        // Get the canvas as PNG
        return canvas.toDataURL('image/png');
      }
      
      return null;
    });
    
    if (imageBase64 && imageBase64.startsWith('data:image/png')) {
      console.error('Step 6: Saving exported image...');
      
      const base64Data = imageBase64.replace(/^data:image\/png;base64,/, '');
      const buffer = Buffer.from(base64Data, 'base64');
      fs.writeFileSync(outputFile, buffer);
      
      console.error('✓ Conversion successful using canvas export!');
      console.error('Saved to:', outputFile);
      
      const stats = fs.statSync(outputFile);
      console.error(`File size: ${(stats.size / 1024).toFixed(2)} KB`);
    } else {
      throw new Error('Failed to export image from Excalidraw');
    }
    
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
  console.error('Usage: node mermaid-to-excalidraw-precise-export.js <input.mmd> <output.png>');
  process.exit(1);
}

const inputFile = process.argv[2];
const outputFile = process.argv[3];

if (!fs.existsSync(inputFile)) {
  console.error('Error: Input file does not exist:', inputFile);
  process.exit(1);
}

convertMermaidToExcalidrawPNG(inputFile, outputFile);
