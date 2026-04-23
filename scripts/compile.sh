#!/bin/bash

# Hadoop MapReduce Compilation Script
# Compiles Java source files into JAR files for Hadoop

echo "=== Hadoop MapReduce Compilation Script ==="
echo ""

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Create build directory
echo -e "${BLUE}Creating build directories...${NC}"
mkdir -p build/classes
mkdir -p jars

# Copy source files to namenode container
echo -e "${BLUE}Copying source files to namenode container...${NC}"
docker cp src/polyu namenode:/tmp/

# Compile all Java files inside the container
echo ""
echo -e "${BLUE}Compiling Java files...${NC}"

# Array of programs to compile
declare -a programs=("WordCount" "WordCountLongerThan5" "WordCountEndsWithS" "WordCountStartsWithA" "WordCountLongerThan10")
declare -a jarnames=("wordcount.jar" "wordcount-longer5.jar" "wordcount-endswith-s.jar" "wordcount-startswith-a.jar" "wordcount-longer10.jar")

for i in "${!programs[@]}"; do
    program="${programs[$i]}"
    jarfile="${jarnames[$i]}"

    echo ""
    echo -e "${GREEN}>>> Compiling $program...${NC}"

    # Compile the Java file
    docker exec namenode bash -c "cd /tmp && \
        export HADOOP_CLASSPATH=\$(hadoop classpath) && \
        javac -classpath \$HADOOP_CLASSPATH polyu/bigdata/${program}.java"

    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ Compilation successful for $program${NC}"

        # Create JAR file
        echo -e "${BLUE}Creating JAR file: $jarfile${NC}"
        docker exec namenode bash -c "cd /tmp && \
            jar -cvf ${program}.jar polyu/bigdata/*.class" > /dev/null 2>&1

        # Copy JAR back to host
        docker cp namenode:/tmp/${program}.jar jars/$jarfile
        echo -e "${GREEN}✓ JAR created: jars/$jarfile${NC}"
    else
        echo -e "${RED}✗ Compilation failed for $program${NC}"
    fi
done

# Cleanup
echo ""
echo -e "${BLUE}Cleaning up temporary files...${NC}"
docker exec namenode rm -rf /tmp/polyu /tmp/*.jar

echo ""
echo -e "${GREEN}=== Compilation Complete! ===${NC}"
echo ""
echo "JAR files created in ./jars/ directory:"
ls -lh jars/
