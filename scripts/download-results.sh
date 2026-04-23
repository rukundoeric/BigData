#!/bin/bash

# Download MapReduce Results Script
# Downloads all job outputs from HDFS to local results directory

echo "=== Downloading MapReduce Results ==="
echo ""

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Create results directory
echo -e "${BLUE}Creating results directory...${NC}"
mkdir -p results

# Define job outputs to download
declare -a jobs=(
    "wordcount:wordcount-results.txt"
    "wordcount-longer5:wordcount-longer5-results.txt"
    "wordcount-endswith-s:wordcount-endswith-s-results.txt"
    "wordcount-startswith-a:wordcount-startswith-a-results.txt"
    "wordcount-longer10:wordcount-longer10-results.txt"
)

echo ""
echo -e "${BLUE}Downloading job outputs from HDFS...${NC}"
echo ""

# Download each job result
for job_info in "${jobs[@]}"; do
    IFS=':' read -r hdfs_dir local_file <<< "$job_info"

    echo -e "${GREEN}>>> Downloading: $hdfs_dir${NC}"

    # Check if output exists in HDFS
    if docker exec namenode hdfs dfs -test -e /output/$hdfs_dir/part-r-00000 2>/dev/null; then
        # Download from HDFS to container's /tmp
        docker exec namenode hdfs dfs -get /output/$hdfs_dir/part-r-00000 /tmp/$local_file 2>/dev/null

        # Copy from container to local
        docker cp namenode:/tmp/$local_file results/$local_file 2>/dev/null

        # Clean up container's /tmp
        docker exec namenode rm -f /tmp/$local_file 2>/dev/null

        if [ -f "results/$local_file" ]; then
            lines=$(wc -l < results/$local_file)
            size=$(du -h results/$local_file | cut -f1)
            echo -e "${GREEN}✓ Downloaded: results/$local_file ($lines lines, $size)${NC}"
        else
            echo -e "${RED}✗ Failed to download $hdfs_dir${NC}"
        fi
    else
        echo -e "${YELLOW}⚠ Output not found: /output/$hdfs_dir${NC}"
    fi

    echo ""
done

echo -e "${GREEN}=== Download Complete! ===${NC}"
echo ""
echo -e "${BLUE}Results saved in ./results/ directory:${NC}"
ls -lh results/
echo ""
echo -e "${YELLOW}To view results:${NC}"
echo "cat results/wordcount-results.txt"
echo "cat results/wordcount-longer5-results.txt"
echo "cat results/wordcount-endswith-s-results.txt"
echo "cat results/wordcount-startswith-a-results.txt"
echo "cat results/wordcount-longer10-results.txt"
