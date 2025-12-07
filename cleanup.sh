#!/bin/bash

echo "🗑️  Starting Cleanup Process..."
echo "⚠️  WARNING: This will destroy the AWS Cluster and Networking."
read -p "Are you sure you want to proceed? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]
then
    echo "Cleanup cancelled."
    exit 1
fi

echo "   -> Destroying Infrastructure via Terraform..."
cd terraform

terraform destroy -auto-approve

echo "✅ Cleanup Complete. AWS resources have been removed."