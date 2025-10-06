#!/bin/bash
python_files=()
echo "Changed Python (.py) Files: "
for file in $CHANGED_FILES; do            
    if [[ "$file" = *".py" ]]
    then
        echo $file
        python_files+=("$file")
    fi
done
echo "Found ${#python_files[@]} Python files to lint."

if [ ${#python_files[@]} -gt 0 ]
    then
        pip3 -q install -r orchestration/python_lint/requirements.txt
        flake8 --config=orchestration/python_lint/.flake8 ${python_files[@]} && echo "Congrats, no lint issues were found!"          
fi
