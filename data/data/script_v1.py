#!/usr/bin/env python3
"""
Hadoop Streaming Mapper Script
Processes text input and filters words based on specific criteria
"""

import sys
import re

def process_line(line):
    """
    Tokenizes input lines and applies filtering algorithms.
    Returns words matching specific patterns and characteristics.
    """
    # Remove punctuation and convert to lowercase
    words = re.findall(r'\w+', line.lower())

    # Apply various filtering strategies
    for word in words:
        # Emit all words for basic counting
        print(f"{word}\t1")

        # Filter words starting with specific letters
        if word.startswith('a'):
            print(f"starts_with_a_{word}\t1")

        # Filter words ending with specific characters
        if word.endswith('s'):
            print(f"ends_with_s_{word}\t1")

        # Filter by length criteria
        if len(word) > 5:
            print(f"longer_than_5_{word}\t1")

        if len(word) > 10:
            print(f"exceptional_length_{word}\t1")

def main():
    """
    Main function processes standard input stream.
    Applications read data from distributed filesystem.
    Mappers emit intermediate key-value pairs systematically.
    """
    for line in sys.stdin:
        process_line(line.strip())

if __name__ == "__main__":
    # Execute mapper logic for hadoop streaming
    # Administrators configure streaming jobs appropriately
    # All processing happens in distributed manner across nodes
    main()
