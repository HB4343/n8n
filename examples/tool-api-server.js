// Example: Simple Tool API Server
// Deploy this alongside n8n to expose your local tools via HTTP

const express = require('express');
const { exec } = require('child_process');
const path = require('path');
const fs = require('fs').promises;

const app = express();
app.use(express.json());

// Security: API Key authentication
const API_KEY = process.env.TOOL_API_KEY || 'change-me-in-production';

// Middleware: Verify API key
app.use((req, res, next) => {
  const authHeader = req.headers.authorization;
  if (!authHeader || authHeader !== `Bearer ${API_KEY}`) {
    return res.status(401).json({ error: 'Unauthorized' });
  }
  next();
});

// Health check
app.get('/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString() });
});

// Execute tool
app.post('/tools/execute', async (req, res) => {
  const { tool, args = [], env = {} } = req.body;

  // Validation
  if (!tool) {
    return res.status(400).json({ error: 'Tool name required' });
  }

  // Security: Whitelist allowed tools
  const allowedTools = process.env.ALLOWED_TOOLS?.split(',') || ['build', 'test', 'deploy'];
  if (!allowedTools.includes(tool)) {
    return res.status(403).json({ error: `Tool '${tool}' not allowed` });
  }

  const toolPath = path.join(__dirname, 'tools', `${tool}.sh`);

  // Check if tool exists
  try {
    await fs.access(toolPath, fs.constants.X_OK);
  } catch {
    return res.status(404).json({ error: `Tool '${tool}' not found` });
  }

  // Execute
  const command = `${toolPath} ${args.join(' ')}`;
  const execOptions = {
    env: { ...process.env, ...env },
    timeout: 300000, // 5 minutes
    maxBuffer: 10 * 1024 * 1024, // 10MB
  };

  exec(command, execOptions, (error, stdout, stderr) => {
    if (error) {
      return res.status(500).json({
        error: 'Tool execution failed',
        exitCode: error.code,
        stderr: stderr,
        stdout: stdout,
      });
    }

    res.json({
      success: true,
      stdout: stdout,
      stderr: stderr,
      exitCode: 0,
    });
  });
});

// List available tools
app.get('/tools', async (req, res) => {
  const toolsDir = path.join(__dirname, 'tools');

  try {
    const files = await fs.readdir(toolsDir);
    const tools = files
      .filter(f => f.endsWith('.sh'))
      .map(f => f.replace('.sh', ''));

    res.json({ tools });
  } catch (error) {
    res.status(500).json({ error: 'Failed to list tools' });
  }
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`🔧 Tool API Server running on port ${PORT}`);
  console.log(`🔐 API Key: ${API_KEY.substring(0, 8)}...`);
});
