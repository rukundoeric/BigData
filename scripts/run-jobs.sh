#!/bin/bash

# Hadoop MapReduce Job Execution Script
# Runs all WordCount variations on HDFS data

echo "=== Hadoop MapReduce Job Execution Script ==="
echo ""

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Check if JAR files exist
if [ ! -d "jars" ] || [ -z "$(ls -A jars 2>/dev/null)" ]; then
    echo -e "${RED}Error: JAR files not found. Please run ./scripts/compile.sh first.${NC}"
    exit 1
fi

# Copy JAR files to namenode container
echo -e "${BLUE}Copying JAR files to namenode container...${NC}"
docker cp jars namenode:/tmp/

# Define jobs
declare -a jobs=(
    "wordcount.jar:polyu.bigdata.WordCount:/emma:/output/wordcount:Original WordCount"
    "wordcount-longer5.jar:polyu.bigdata.WordCountLongerThan5:/emma:/output/wordcount-longer5:Words Longer Than 5"
    "wordcount-endswith-s.jar:polyu.bigdata.WordCountEndsWithS:/emma:/output/wordcount-endswith-s:Words Ending with 's'"
    "wordcount-startswith-a.jar:polyu.bigdata.WordCountStartsWithA:/emma:/output/wordcount-startswith-a:Words Starting with 'a'"
    "wordcount-longer10.jar:polyu.bigdata.WordCountLongerThan10:/emma:/output/wordcount-longer10:Words Longer Than 10"
)

echo ""
echo -e "${YELLOW}Running MapReduce Jobs...${NC}"
echo ""

# Run each job
for job_info in "${jobs[@]}"; do
    IFS=':' read -r jarfile mainclass inputpath outputpath description <<< "$job_info"

    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}Job: $description${NC}"
    echo -e "${GREEN}========================================${NC}"

    # Remove output directory if exists
    echo -e "${BLUE}Cleaning up previous output...${NC}"
    docker exec namenode hdfs dfs -rm -r -f $outputpath 2>/dev/null

    # Run the job
    echo -e "${BLUE}Running MapReduce job...${NC}"
    docker exec namenode bash -c "hadoop jar /tmp/jars/$jarfile $mainclass $inputpath $outputpath"

    if [ $? -eq 0 ]; then
        echo ""
        echo -e "${GREEN}✓ Job completed successfully!${NC}"
        echo ""
        echo -e "${BLUE}Output Preview (first 20 lines):${NC}"
        docker exec namenode hdfs dfs -cat $outputpath/part-r-00000 | head -20
        echo ""
        echo -e "${YELLOW}Full output location: $outputpath${NC}"
        echo -e "${YELLOW}To view full output: docker exec namenode hdfs dfs -cat $outputpath/part-r-00000${NC}"
    else
        echo -e "${RED}✗ Job failed!${NC}"
    fi

    echo ""
    echo ""
done

echo -e "${GREEN}=== All Jobs Complete! ===${NC}"
echo ""
echo -e "${BLUE}Summary of Output Locations:${NC}"
docker exec namenode hdfs dfs -ls /output
echo ""
echo -e "${YELLOW}To view any output:${NC}"
echo "docker exec namenode hdfs dfs -cat /output/<job-name>/part-r-00000"
