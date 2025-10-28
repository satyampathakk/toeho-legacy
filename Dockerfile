# Use official Node.js image
FROM node:14-alpine

# Set working directory
WORKDIR /app

# Install required system tools
RUN apk add --no-cache bash git dos2unix

# Clone your target GitHub repo (optional; replace if not needed)
RUN git clone https://github.com/achievethecore/atc-coherence-map.git /app

# Copy the update script into container
COPY update.sh /app/update.sh

# Copy the webpack update script into container
COPY web.sh /app/web.sh

# Ensure line endings are Linux-friendly and executable
RUN dos2unix /app/update.sh && chmod +x /app/update.sh
RUN dos2unix /app/web.sh && chmod +x /app/web.sh

# Install dependencies
RUN npm install

# Run your patch/update script
RUN bash /app/update.sh

# Run the webpack config update script
RUN bash /app/web.sh

# Expose default app port (modify if needed)
EXPOSE 3000

# Start app (change as required)
CMD ["npm", "start"]
