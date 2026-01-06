#!/bin/bash

OUTPUT_FILE="LINAZ_PROTOCOL_COMPILATION.md"
echo "# Linaz Protocol - Code Compilation" > $OUTPUT_FILE
echo "" >> $OUTPUT_FILE
echo "**Repository:** Linaz Middleware / linaz-protocol" >> $OUTPUT_FILE
echo "" >> $OUTPUT_FILE
echo "**Compilation Date:** $(date)" >> $OUTPUT_FILE
echo "" >> $OUTPUT_FILE
echo "---" >> $OUTPUT_FILE
echo "" >> $OUTPUT_FILE

# Get repository structure
echo "## Repository Structure" >> $OUTPUT_FILE
echo "\`\`\`" >> $OUTPUT_FILE
find . -type f ! -path "./node_modules/*" ! -path "./.git/*" \
  ! -name "*.png" ! -name "*.jpg" ! -name "*.gif" \
  ! -name "*.ico" ! -name "*.pdf" | sort | head -100 >> $OUTPUT_FILE
echo "\`\`\`" >> $OUTPUT_FILE
echo "" >> $OUTPUT_FILE

# Include source code files
echo "## Source Code Files" >> $OUTPUT_FILE
echo "" >> $OUTPUT_FILE

find . -type f \( -name "*.sol" -o -name "*.js" -o -name "*.cjs" -o -name "*.ts" \) \
  ! -path "./node_modules/*" ! -path "./.git/*" \
  ! -name $OUTPUT_FILE | head -20 | while read file; do
    
    filename=$(echo "$file" | sed 's/\.\///')
    extension="${filename##*.}"
    
    echo "### \`$filename\`" >> $OUTPUT_FILE
    echo "" >> $OUTPUT_FILE
    echo "\`\`\`$extension" >> $OUTPUT_FILE
    head -100 "$file" >> $OUTPUT_FILE
    [ $(wc -l < "$file") -gt 100 ] && echo "..." && echo "// [TRUNCATED - TOTAL LINES: $(wc -l < "$file")]" >> $OUTPUT_FILE
    echo "" >> $OUTPUT_FILE
    echo "\`\`\`" >> $OUTPUT_FILE
    echo "" >> $OUTPUT_FILE
done

echo "## File Statistics" >> $OUTPUT_FILE
echo "\`\`\`" >> $OUTPUT_FILE
find . -type f \( -name "*.sol" -o -name "*.js" -o -name "*.cjs" -o -name "*.ts" \) \
  ! -path "./node_modules/*" ! -path "./.git/*" | wc -l | xargs echo "Total code files:" >> $OUTPUT_FILE
echo "\`\`\`" >> $OUTPUT_FILE

echo "Compilation complete: $OUTPUT_FILE"
