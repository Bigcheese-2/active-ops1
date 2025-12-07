#!/bin/bash

set -e

echo "🧪 Starting Automated Tests..."

echo "   -> Fetching LoadBalancer URL..."
SERVICE_URL=$(kubectl get svc activeapp-service -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')

if [ -z "$SERVICE_URL" ]; then
    echo "❌ Error: Could not find LoadBalancer URL. Is the service deployed?"
    exit 1
fi

echo "   -> Target: http://$SERVICE_URL"

MAX_RETRIES=20
COUNT=0
echo "   -> Waiting for DNS propagation (this can take 2 minutes)..."

while true; do
    STATUS_CODE=$(curl -s -o /dev/null -w "%{http_code}" --max-time 5 "http://$SERVICE_URL" || echo "000")
    
    if [ "$STATUS_CODE" == "200" ]; then
        echo "   -> Connection successful (HTTP 200)!"
        break
    fi

    COUNT=$((COUNT+1))
    if [ $COUNT -ge $MAX_RETRIES ]; then
        echo "❌ Timeout waiting for Load Balancer to become ready."
        exit 1
    fi
    
    echo "      ... attempt $COUNT/$MAX_RETRIES (Status: $STATUS_CODE). Retrying in 10s..."
    sleep 10
done

echo "   -> Validating JSON Response..."
RESPONSE=$(curl -s "http://$SERVICE_URL")
echo "      Received: $RESPONSE"

if [[ "$RESPONSE" == *"Automate all the things!"* ]]; then
    echo "✅ TEST PASSED: Application is returning the correct JSON."
    exit 0
else
    echo "❌ TEST FAILED: Response did not contain expected message."
    exit 1
fi