#!/usr/bin/env node

/**
 * Precise Mermaid to Excalidraw PNG exporter using official API
 * Usage: node mermaid-to-excalidraw-precise.js <input.mmd> <output.png>
 */

const fs = require('fs');
const { createCanvas } = require('canvas');
const { parseMermaidToExcalidraw } = require('@excalidraw/mermaid-to-excalidraw');

async function convertMermaidToExcalidrawPNG(inputFile, outputFile) {
  try {
    const mermaidCode = fs.readFileSync(inputFile, 'utf8').trim();
    
    console.error('Converting Mermaid to Excalidraw using official API...');
    console.error('Input:', inputFile);
    console.error('Output:', outputFile);
    
    console.error('Step 1: Parsing Mermaid to Excalidraw elements...');
    
    // Convert Mermaid to Excalidraw elements
    const { elements, files } = await parseMermaidToExcalidraw(mermaidCode, {
      fontSize: 16,
    });
    
    console.error(`Step 2: Generated ${elements.length} elements`);
    
    // Calculate bounding box
    let minX = Infinity, minY = Infinity, maxX = -Infinity, maxY = -Infinity;
    
    elements.forEach(el => {
      if (el.x !== undefined && el.y !== undefined) {
        const x1 = el.x;
        const y1 = el.y;
        const x2 = el.x + (el.width || 0);
        const y2 = el.y + (el.height || 0);
        
        minX = Math.min(minX, x1);
        minY = Math.min(minY, y1);
        maxX = Math.max(maxX, x2);
        maxY = Math.max(maxY, y2);
      }
    });
    
    const padding = 40;
    const width = Math.ceil(maxX - minX + padding * 2);
    const height = Math.ceil(maxY - minY + padding * 2);
    
    console.error(`Step 3: Canvas size: ${width}x${height}`);
    
    // Create canvas
    const canvas = createCanvas(width, height);
    const ctx = canvas.getContext('2d');
    
    // Fill background
    ctx.fillStyle = '#ffffff';
    ctx.fillRect(0, 0, width, height);
    
    // Offset for centering
    const offsetX = -minX + padding;
    const offsetY = -minY + padding;
    
    console.error('Step 4: Rendering elements...');
    
    // Render elements
    elements.forEach(el => {
      ctx.save();
      
      const x = el.x + offsetX;
      const y = el.y + offsetY;
      
      // Set stroke style
      ctx.strokeStyle = el.strokeColor || '#000000';
      ctx.lineWidth = el.strokeWidth || 2;
      ctx.fillStyle = el.backgroundColor || 'transparent';
      
      if (el.type === 'rectangle') {
        // Draw rectangle with hand-drawn style
        ctx.beginPath();
        ctx.rect(x, y, el.width, el.height);
        if (el.backgroundColor && el.backgroundColor !== 'transparent') {
          ctx.fill();
        }
        ctx.stroke();
        
        // Draw text
        if (el.text) {
          ctx.fillStyle = el.strokeColor || '#000000';
          ctx.font = `${el.fontSize || 16}px Arial`;
          ctx.textAlign = 'center';
          ctx.textBaseline = 'middle';
          ctx.fillText(el.text, x + el.width / 2, y + el.height / 2);
        }
      } else if (el.type === 'diamond') {
        // Draw diamond
        ctx.beginPath();
        ctx.moveTo(x + el.width / 2, y);
        ctx.lineTo(x + el.width, y + el.height / 2);
        ctx.lineTo(x + el.width / 2, y + el.height);
        ctx.lineTo(x, y + el.height / 2);
        ctx.closePath();
        if (el.backgroundColor && el.backgroundColor !== 'transparent') {
          ctx.fill();
        }
        ctx.stroke();
        
        if (el.text) {
          ctx.fillStyle = el.strokeColor || '#000000';
          ctx.font = `${el.fontSize || 16}px Arial`;
          ctx.textAlign = 'center';
          ctx.textBaseline = 'middle';
          ctx.fillText(el.text, x + el.width / 2, y + el.height / 2);
        }
      } else if (el.type === 'ellipse') {
        // Draw ellipse
        ctx.beginPath();
        ctx.ellipse(x + el.width / 2, y + el.height / 2, el.width / 2, el.height / 2, 0, 0, 2 * Math.PI);
        if (el.backgroundColor && el.backgroundColor !== 'transparent') {
          ctx.fill();
        }
        ctx.stroke();
        
        if (el.text) {
          ctx.fillStyle = el.strokeColor || '#000000';
          ctx.font = `${el.fontSize || 16}px Arial`;
          ctx.textAlign = 'center';
          ctx.textBaseline = 'middle';
          ctx.fillText(el.text, x + el.width / 2, y + el.height / 2);
        }
      } else if (el.type === 'arrow' || el.type === 'line') {
        // Draw arrow/line
        const points = el.points || [[0, 0], [el.width || 0, el.height || 0]];
        
        ctx.beginPath();
        ctx.moveTo(x + points[0][0], y + points[0][1]);
        for (let i = 1; i < points.length; i++) {
          ctx.lineTo(x + points[i][0], y + points[i][1]);
        }
        ctx.stroke();
        
        // Draw arrowhead if it's an arrow
        if (el.type === 'arrow' && points.length >= 2) {
          const lastPoint = points[points.length - 1];
          const secondLastPoint = points[points.length - 2];
          const angle = Math.atan2(lastPoint[1] - secondLastPoint[1], lastPoint[0] - secondLastPoint[0]);
          const arrowSize = 10;
          
          ctx.beginPath();
          ctx.moveTo(x + lastPoint[0], y + lastPoint[1]);
          ctx.lineTo(
            x + lastPoint[0] - arrowSize * Math.cos(angle - Math.PI / 6),
            y + lastPoint[1] - arrowSize * Math.sin(angle - Math.PI / 6)
          );
          ctx.moveTo(x + lastPoint[0], y + lastPoint[1]);
          ctx.lineTo(
            x + lastPoint[0] - arrowSize * Math.cos(angle + Math.PI / 6),
            y + lastPoint[1] - arrowSize * Math.sin(angle + Math.PI / 6)
          );
          ctx.stroke();
        }
        
        // Draw label if exists
        if (el.text) {
          const midPoint = points[Math.floor(points.length / 2)];
          ctx.fillStyle = el.strokeColor || '#000000';
          ctx.font = `${el.fontSize || 14}px Arial`;
          ctx.textAlign = 'center';
          ctx.textBaseline = 'middle';
          ctx.fillText(el.text, x + midPoint[0], y + midPoint[1] - 10);
        }
      } else if (el.type === 'text') {
        // Draw text element
        ctx.fillStyle = el.strokeColor || '#000000';
        ctx.font = `${el.fontSize || 16}px Arial`;
        ctx.textAlign = el.textAlign || 'left';
        ctx.textBaseline = 'top';
        ctx.fillText(el.text || '', x, y);
      }
      
      ctx.restore();
    });
    
    console.error('Step 5: Saving PNG...');
    
    // Save to file
    const buffer = canvas.toBuffer('image/png');
    fs.writeFileSync(outputFile, buffer);
    
    console.error('✓ Conversion successful!');
    console.error('Saved to:', outputFile);
    console.error(`Image size: ${width}x${height}`);
    
  } catch (error) {
    console.error('✗ Conversion failed:', error.message);
    console.error('Stack:', error.stack);
    process.exit(1);
  }
}

// Main
if (process.argv.length < 4) {
  console.error('Usage: node mermaid-to-excalidraw-precise.js <input.mmd> <output.png>');
  process.exit(1);
}

const inputFile = process.argv[2];
const outputFile = process.argv[3];

if (!fs.existsSync(inputFile)) {
  console.error('Error: Input file does not exist:', inputFile);
  process.exit(1);
}

convertMermaidToExcalidrawPNG(inputFile, outputFile);
