#!/bin/bash
# ------------------------------------------------------------
# Script: update-webpack-config-and-install.sh
# Purpose: Replace ./app/webpack.config.js and run npm install
# Works in any environment (Docker, Linux, macOS, WSL)
# ------------------------------------------------------------

# Ensure script runs from the project root

PROJECT_DIR="/app"

CONFIG_FILE="$PROJECT_DIR/webpack.config.js"

echo "📁 Project directory detected: $PROJECT_DIR"

# Check if target folder exists
if [[ ! -d "$PROJECT_DIR" ]]; then
  echo "❌ Error: $PROJECT_DIR not found!"
  exit 1
fi

# Remove existing webpack.config.js
if [[ -f "$CONFIG_FILE" ]]; then
  echo "🧹 Removing old webpack.config.js..."
  rm -f "$CONFIG_FILE"
fi

# Write new webpack.config.js
echo "📝 Creating new webpack.config.js..."
cat <<'EOF' > "$CONFIG_FILE"
var webpack = require('webpack');
var ExtractTextPlugin = require('extract-text-webpack-plugin');
var extractPlugin = new ExtractTextPlugin({
  filename: 'bundle.css'
});
var path = require("path");

module.exports = {
  cache: true,
  entry: './app',
  devtool: 'source-map',
  output: {
    filename: 'browser-bundle.js',
    path: path.join(__dirname, "build"), 
    publicPath: 'https://achievethecore.org/coherence-map/',
  },
  devServer: {
    host: '0.0.0.0',            // 👈 allows external connections
    port: 8080,                 // same port you’re exposing
    allowedHosts: ['all', '*'], // allow access from any host
    historyApiFallback: {
      index: '/index.html'
    },
    proxy: {
      '/coherence-map': {
        target: 'http://localhost:8080',
        pathRewrite: { '^/coherence-map': '' }
      }
    }
  },
  externals: {
    jquery: '$'
  },
  module: {
    loaders: [
      { test: /\.js$/, exclude: /node_modules/, loader: 'babel-loader?optional[]=es7.classProperties' },
      { test: /\.css$/, loader: ['style-loader', 'css-loader'] },
      {
        test: /\.scss$/, // made scss
        use: extractPlugin.extract({
          use: ['css-loader', 'sass-loader']
        })
      }
    ],
  },
  plugins: [
    new webpack.DefinePlugin({
      'process.env.NODE_ENV': JSON.stringify(process.env.NODE_ENV)
    }),
    extractPlugin
  ]
};
EOF

echo "✅ webpack.config.js updated successfully!"

# Move to /app for npm install
cd "$PROJECT_DIR" || exit 1

# Install dependencies
echo "📦 Running npm install..."
npm install

echo "✅ Done! You can now run your app with:"
echo "   npm run start"
