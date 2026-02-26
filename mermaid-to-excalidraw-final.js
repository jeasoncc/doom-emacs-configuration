#!/usr/bin/env node

/**
 * Precise Mermaid to Excalidraw PNG using Excalidraw's export button
 * Usage: node mermaid-to-excalidraw-export-button.js <input.mmd> <output.png>
 */

const fs = require('fs');
const puppeteer = require('puppeteer');

const delay = (ms) => new Promise(resolve => setTimeout(resolve, ms));

async function convertMermaidToExcalidrawPNG(inputFile, outputFile) {
  let browser;
  try {
    const mermaidCode = fs.readFileSync(inputFile, 'utf8').trim();
    
    console.error('Converting Mermaid to Excalidraw using export functionality...');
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
    
    // Set up download behavior
    const client = await page.target().createCDPSession();
    await client.send('Page.setDownloadBehavior', {
      behavior: 'allow',
      downloadPath: '/tmp'
    });
    
    await page.setViewport({ width: 1920, height: 1080 });
    
    console.error('Step 2: Loading Excalidraw...');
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
    
    console.error('Step 5: Triggering export via Excalidraw API...');
    
    // Use Excalidraw's internal export API
    const imageData = await page.evaluate(async () => {
      // Try to access Excalidraw's app state and elements
      const app = window.EXCALIDRAW_APP || window.excalidrawAPI;
      
      if (app && app.getSceneElements) {
        const elements = app.getSceneElements();
        const appState = app.getAppState();
        
        // Calculate bounding box of all elements
        let minX = Infinity, minY = Infinity, maxX = -Infinity, maxY = -Infinity;
        
        elements.forEach(el => {
          if (el.x !== undefined && el.y !== undefined) {
            minX = Math.min(minX, el.x);
            minY = Math.min(minY, el.y);
            maxX = Math.max(maxX, el.x + (el.width || 0));
            maxY = Math.max(maxY, el.y + (el.height || 0));
          }
        });
        
        const padding = 20;
        const width = maxX - minX + padding * 2;
        const height = maxY - minY + padding * 2;
        
        return {
          success: true,
          bounds: { minX, minY, maxX, maxY, width, height },
          elementCount: elements.length
        };
      }
      
      // Fallback: get canvas and crop to content
      const canvas = document.querySelector('canvas.excalidraw__canvas');
      if (canvas) {
        // Get canvas data
        const dataURL = canvas.toDataURL('image/png');
        return {
          success: true,
          dataURL: dataURL,
          method: 'canvas'
        };
      }
      
      return { success: false };
    });
    
    if (imageData.success && imageData.dataURL) {
      console.error('Step 6: Saving exported image...');
      
      const base64Data = imageData.dataURL.replace(/^data:image\/png;base64,/, '');
      const buffer = Buffer.from(base64Data, 'base64');
      fs.writeFileSync(outputFile, buffer);
      
      console.error('✓ Conversion successful!');
      console.error('Method:', imageData.method || 'API');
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
  console.error('Usage: node mermaid-to-excalidraw-export-button.js <input.mmd> <output.png>');
  process.exit(1);
}

const inputFile = process.argv[2];
const outputFile = process.argv[3];

if (!fs.existsSync(inputFile)) {
  console.error('Error: Input file does not exist:', inputFile);
  process.exit(1);
}

convertMermaidToExcalidrawPNG(inputFile, outputFile);
