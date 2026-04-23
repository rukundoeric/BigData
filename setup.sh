#!/bin/bash

# HDFS Setup Script - Upload files to /emma directory
# Author: Emma
# Date: 2026-04-23

echo "=== HDFS Setup Script ==="
echo ""

# Step 1: Create data directory if it doesn't exist
# echo "Step 1: Creating data directory..."
# mkdir -p data
# cd data

# Step 2: Generate 10 files with specified sizes
# echo "Step 2: Generating 10 files..."
# mkfile 10m How_do_i_call_class_member.mp4
# mkfile 5k input.txt
# mkfile 300m sentimatedata.txt
# mkfile 12m log_file_01.log
# mkfile 50m training_data.csv
# mkfile 1g large_dataset.zip
# mkfile 200k readme.md
# mkfile 80m video_lecture_2.mp4
# mkfile 15m script_v1.py
# mkfile 45m output_results.txt

# echo "Files created successfully!"
# ls -lh
# cd ..

# Step 3: Start Hadoop containers
echo ""
echo "Step 3: Starting Hadoop Docker containers..."
docker-compose up -d

echo "Waiting for Hadoop to initialize (30 seconds)..."
sleep 30

# Step 4: Create /emma directory in HDFS
echo ""
echo "Step 4: Creating /emma directory in HDFS..."
docker exec namenode hdfs dfs -mkdir -p /emma

# Step 5: Upload all files to HDFS
echo ""
echo "Step 5: Uploading files to HDFS /emma/..."
docker exec namenode sh -c "hdfs dfs -put /data/data/* /emma/"

# Step 6: Verify upload
echo ""
echo "Step 6: Verifying files in HDFS..."
docker exec namenode hdfs dfs -ls /emma

echo ""
echo "=== Setup Complete! ==="
