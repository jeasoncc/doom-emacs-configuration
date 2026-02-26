#!/usr/bin/env node

/**
 * Mermaid to Excalidraw PNG converter - mmdc wrapper
 * This script mimics mmdc CLI interface but outputs Excalidraw-style diagrams
 * Usage: node mermaid-excalidraw-wrapper.js -i input.mmd -o output.png
 */

const fs = require('fs');
const puppeteer = require('puppeteer');
const path = require('path');

// Parse command line arguments
function parseArgs() {
  const args = process.argv.slice(2);
  const result = {};
  
  for (let i = 0; i < args.length; i++) {
    if (args[i] === '-i' && i + 1 < args.length) {
      result.input = args[i + 1];
      i++;
    } else if (args[i] === '-o' && i + 1 < args.length) {
      result.output = args[i + 1];
      i++;
    }
  }
  
  return result;
}

async function convertToExcalidrawPNG(inputFile, outputFile) {
  let browser;
  try {
    const mermaidCode = fs.readFileSync(inputFile, 'utf8').trim();
    
    console.error('Converting Mermaid to Excalidraw PNG...');
    
    browser = await puppeteer.launch({
      headless: 'new',
      args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage']
    });
    
    const page = await browser.newPage();
    await page.setViewport({ width: 1920, height: 1080, deviceScaleFactor: 2 });
    
    // Create HTML with Excalidraw conversion
    const html = `
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <style>
    body { margin: 0; padding: 20px; background: white; }
    #container { display: inline-block; }
  </style>
</head>
<body>
  <div id="container"></div>
  <script type="module">
    import { parseMermaidToExcalidraw } from 'https://unpkg.com/@excalidraw/mermaid-to-excalidraw@2.0.0/dist/index.mjs';
    
    const mermaidCode = ${JSON.stringify(mermaidCode)};
    
    async function render() {
      try {
        const { elements } = await parseMermaidToExcalidraw(mermaidCode, { fontSize: 16 });
        
        // Calculate bounding box
        let minX = Infinity, minY = Infinity, maxX = -Infinity, maxY = -Infinity;
        elements.forEach(el => {
          if (el.x !== undefined && el.y !== undefined) {
            minX = Math.min(minX, el.x);
            minY = Math.min(minY, el.y);
            maxX = Math.max(maxX, el.x + (el.width || 0));
            maxY = Math.max(maxY, el.y + (el.height || 0));
          }
        });
        
        const padding = 40;
        const width = maxX - minX + padding * 2;
        const height = maxY - minY + padding * 2;
        
        // Create SVG
        const svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
        svg.setAttribute('width', width);
        svg.setAttribute('height', height);
        svg.setAttribute('viewBox', \`0 0 \${width} \${height}\`);
        
        // Render elements as simple shapes
        elements.forEach(el => {
          const offsetX = -minX + padding;
          const offsetY = -minY + padding;
          
          if (el.type === 'rectangle') {
            const rect = document.createElementNS('http://www.w3.org/2000/svg', 'rect');
            rect.setAttribute('x', el.x + offsetX);
            rect.setAttribute('y', el.y + offsetY);
            rect.setAttribute('width', el.width);
            rect.setAttribute('height', el.height);
            rect.setAttribute('fill', el.backgroundColor || '#fff');
            rect.setAttribute('stroke', el.strokeColor || '#000');
            rect.setAttribute('stroke-width', el.strokeWidth || 1);
            svg.appendChild(rect);
            
            if (el.text) {
              const text = document.createElementNS('http://www.w3.org/2000/svg', 'text');
              text.setAttribute('x', el.x + offsetX + el.width / 2);
              text.setAttribute('y', el.y + offsetY + el.height / 2);
              text.setAttribute('text-anchor', 'middle');
              text.setAttribute('dominant-baseline', 'middle');
              text.setAttribute('font-size', '14');
              text.textContent = el.text;
              svg.appendChild(text);
            }
          } else if (el.type === 'arrow' || el.type === 'line') {
            const line = document.createElementNS('http://www.w3.org/2000/svg', 'line');
            line.setAttribute('x1', el.x + offsetX);
            line.setAttribute('y1', el.y + offsetY);
            line.setAttribute('x2', el.x + offsetX + (el.width || 0));
            line.setAttribute('y2', el.y + offsetY + (el.height || 0));
            line.setAttribute('stroke', el.strokeColor || '#000');
            line.setAttribute('stroke-width', el.strokeWidth || 2);
            svg.appendChild(line);
          }
        });
        
        document.getElementById('container').appendChild(svg);
        window.renderComplete = true;
      } catch (error) {
        console.error('Render error:', error);
        window.renderError = error.message;
      }
    }
    
    render();
  </script>
</body>
</html>`;
    
    await page.setContent(html);
    await page.waitForFunction(() => window.renderComplete || window.renderError, { timeout: 30000 });
    
    const error = await page.evaluate(() => window.renderError);
    if (error) {
      throw new Error(error);
    }
    
    const container = await page.$('#container');
    await container.screenshot({ path: outputFile, omitBackground: false });
    
    console.error('✓ Conversion successful!');
    
  } catch (error) {
    console.error('✗ Conversion failed:', error.message);
    process.exit(1);
  } finally {
    if (browser) await browser.close();
  }
}

// Main
const args = parseArgs();

if (!args.input || !args.output) {
  console.error('Usage: node mermaid-excalidraw-wrapper.js -i input.mmd -o output.png');
  process.exit(1);
}

if (!fs.existsSync(args.input)) {
  console.error('Error: Input file does not exist:', args.input);
  process.exit(1);
}

convertToExcalidrawPNG(args.input, args.output);
