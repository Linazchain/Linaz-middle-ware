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

# Check for package.json to understand project structure
if [ -f "package.json" ]; then
    echo "## Project Configuration" >> $OUTPUT_FILE
    echo "" >> $OUTPUT_FILE
    echo "### package.json" >> $OUTPUT_FILE
    echo "\`\`\`json" >> $OUTPUT_FILE
    cat package.json >> $OUTPUT_FILE
    echo "" >> $OUTPUT_FILE
    echo "\`\`\`" >> $OUTPUT_FILE
    echo "" >> $OUTPUT_FILE
    echo "---" >> $OUTPUT_FILE
    echo "" >> $OUTPUT_FILE
fi

# List all files in the repository (excluding node_modules and .git)
echo "## Repository Structure" >> $OUTPUT_FILE
echo "" >> $OUTPUT_FILE
echo "\`\`\`" >> $OUTPUT_FILE
find . -type f ! -path "./node_modules/*" ! -path "./.git/*" \
  ! -name "*.png" ! -name "*.jpg" ! -name "*.gif" \
  ! -name "*.ico" ! -name "*.pdf" ! -name $OUTPUT_FILE | sort >> $OUTPUT_FILE
echo "\`\`\`" >> $OUTPUT_FILE
echo "" >> $OUTPUT_FILE

# Compile TypeScript/JavaScript files first (likely the main codebase)
echo "## TypeScript/JavaScript Files" >> $OUTPUT_FILE
echo "" >> $OUTPUT_FILE

find . -type f \( -name "*.ts" -o -name "*.js" -o -name "*.jsx" -o -name "*.tsx" \) \
  ! -path "./node_modules/*" ! -path "./.git/*" \
  ! -name $OUTPUT_FILE | while read file; do
    
    filename=$(echo "$file" | sed 's/\.\///')
    extension="${filename##*.}"
    
    echo "### \`$filename\`" >> $OUTPUT_FILE
    echo "" >> $OUTPUT_FILE
    echo "\`\`\`$extension" >> $OUTPUT_FILE
    # Show first 200 lines to prevent huge files
    head -200 "$file" >> $OUTPUT_FILE
    [ $(wc -l < "$file") -gt 200 ] && echo "..." && echo "// [FILE TRUNCATED - TOTAL LINES: $(wc -l < "$file")]" >> $OUTPUT_FILE
    echo "" >> $OUTPUT_FILE
    echo "\`\`\`" >> $OUTPUT_FILE
    echo "" >> $OUTPUT_FILE
done

# Compile configuration files
echo "## Configuration Files" >> $OUTPUT_FILE
echo "" >> $OUTPUT_FILE

for config_file in "tsconfig.json" "*.config.js" "*.config.ts" ".env*" "*.json" "*.yml" "*.yaml" "dockerfile*" "Dockerfile*"; do
    for file in $(find . -name "$config_file" ! -path "./node_modules/*" ! -path "./.git/*" ! -name $OUTPUT_FILE); do
        if [ -f "$file" ]; then
            filename=$(echo "$file" | sed 's/\.\///')
            extension="${filename##*.}"
            
            echo "### \`$filename\`" >> $OUTPUT_FILE
            echo "" >> $OUTPUT_FILE
            echo "\`\`\`$extension" >> $OUTPUT_FILE
            cat "$file" >> $OUTPUT_FILE
            echo "" >> $OUTPUT_FILE
            echo "\`\`\`" >> $OUTPUT_FILE
            echo "" >> $OUTPUT_FILE
        fi
    done
done

# Compile other source files
echo "## Other Source Files" >> $OUTPUT_FILE
echo "" >> $OUTPUT_FILE

find . -type f \( -name "*.sol" -o -name "*.go" -o -name "*.rs" \
  -o -name "*.py" -o -name "*.java" -o -name "*.cpp" \
  -o -name "*.md" -o -name "*.txt" \) \
  ! -path "./node_modules/*" ! -path "./.git/*" \
  ! -name $OUTPUT_FILE | while read file; do
    
    filename=$(echo "$file" | sed 's/\.\///')
    extension="${filename##*.}"
    
    echo "### \`$filename\`" >> $OUTPUT_FILE
    echo "" >> $OUTPUT_FILE
    echo "\`\`\`$extension" >> $OUTPUT_FILE
    head -100 "$file" >> $OUTPUT_FILE
    [ $(wc -l < "$file") -gt 100 ] && echo "..." && echo "// [FILE TRUNCATED]" >> $OUTPUT_FILE
    echo "" >> $OUTPUT_FILE
    echo "\`\`\`" >> $OUTPUT_FILE
    echo "" >> $OUTPUT_FILE
done

echo "## File Statistics" >> $OUTPUT_FILE
echo "" >> $OUTPUT_FILE
echo "\`\`\`" >> $OUTPUT_FILE
echo "Total TypeScript/JavaScript files: $(find . -type f \( -name "*.ts" -o -name "*.js" -o -name "*.jsx" -o -name "*.tsx" \) ! -path "./node_modules/*" ! -path "./.git/*" | wc -l)" >> $OUTPUT_FILE
echo "Total lines of code (estimate): $(find . -type f \( -name "*.ts" -o -name "*.js" -o -name "*.jsx" -o -name "*.tsx" -o -name "*.sol" -o -name "*.go" \) ! -path "./node_modules/*" ! -path "./.git/*" -exec cat {} \; | wc -l)" >> $OUTPUT_FILE
echo "\`\`\`" >> $OUTPUT_FILE
echo "" >> $OUTPUT_FILE

echo "**Compilation complete!**" >> $OUTPUT_FILE
echo "" >> $OUTPUT_FILE
echo "*Output file: $OUTPUT_FILE*" >> $OUTPUT_FILE

echo "Linaz Protocol compilation created: $OUTPUT_FILE"
echo "File size: $(wc -l < $OUTPUT_FILE) lines"
