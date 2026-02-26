#!/usr/bin/env node

/**
 * Precise Mermaid to Excalidraw PNG exporter using Excalidraw's export API
 * Usage: node mermaid-to-excalidraw-export.js <input.mmd> <output.png>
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
    
    // Set viewport
    await page.setViewport({
      width: 1920,
      height: 1080,
      deviceScaleFactor: 2
    });
    
    console.error('Step 2: Loading Excalidraw...');
    
    // Navigate to Excalidraw
    await page.goto('https://excalidraw.com/', {
      waitUntil: 'networkidle2',
      timeout: 60000
    });
    
    await delay(3000);
    
    console.error('Step 3: Injecting Mermaid code...');
    
    // Close any dialogs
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
    
    // Use Excalidraw's export functionality
    const imageData = await page.evaluate(async () => {
      // Try to access Excalidraw's export API
      if (window.ExcalidrawLib && window.ExcalidrawLib.exportToBlob) {
        const appState = window.ExcalidrawLib.getAppState();
        const elements = window.ExcalidrawLib.getSceneElements();
        
        const blob = await window.ExcalidrawLib.exportToBlob({
          elements: elements,
          appState: appState,
          files: null,
          mimeType: 'image/png',
          quality: 1,
        });
        
        // Convert blob to base64
        return new Promise((resolve) => {
          const reader = new FileReader();
          reader.onloadend = () => resolve(reader.result);
          reader.readAsDataURL(blob);
        });
      }
      
      // Fallback: return null if API not available
      return null;
    });
    
    if (imageData) {
      // Save the exported image
      const base64Data = imageData.replace(/^data:image\/png;base64,/, '');
      const buffer = Buffer.from(base64Data, 'base64');
      fs.writeFileSync(outputFile, buffer);
      
      console.error('✓ Conversion successful using export API!');
    } else {
      // Fallback to screenshot
      console.error('Export API not available, using screenshot fallback...');
      
      const canvas = await page.$('canvas.excalidraw__canvas');
      if (!canvas) {
        throw new Error('Canvas not found');
      }
      
      const boundingBox = await canvas.boundingBox();
      if (!boundingBox) {
        throw new Error('Could not get canvas dimensions');
      }
      
      await page.screenshot({
        path: outputFile,
        clip: {
          x: boundingBox.x,
          y: boundingBox.y,
          width: boundingBox.width,
          height: boundingBox.height
        }
      });
      
      console.error('✓ Conversion successful using screenshot!');
    }
    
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
  console.error('Usage: node mermaid-to-excalidraw-export.js <input.mmd> <output.png>');
  process.exit(1);
}

const inputFile = process.argv[2];
const outputFile = process.argv[3];

if (!fs.existsSync(inputFile)) {
  console.error('Error: Input file does not exist:', inputFile);
  process.exit(1);
}

convertMermaidToExcalidrawPNG(inputFile, outputFile);
