# Use a lightweight Node image
FROM node:18-alpine

# Set working directory inside the container
WORKDIR /app

# Copy package files and install dependencies
COPY package*.json ./
RUN npm install

# Copy the rest of the app code
COPY . .

# Expose port 8080
EXPOSE 8080

# Start the app
CMD ["node", "index.js"]