import re
import subprocess
import os
import logging

# Set up logging
logging.basicConfig(filename='dbml-conversion.log', level=logging.INFO)

# Define the output directory
OUTPUT_DIR = 'outputs'


def ensure_directory_exists(directory):
    """Ensure that the specified directory exists."""
    if not os.path.exists(directory):
        os.makedirs(directory)


def extract_table_ddl(ddl_content):
    """Extract individual table DDLs from the full DDL content."""
    table_ddls = re.split(r'create or replace (?:TRANSIENT )?(?:TABLE|view)', ddl_content, flags=re.IGNORECASE)
    return ['create or replace TABLE' + ddl for ddl in table_ddls[1:] if 'as (' not in ddl.lower()]


def create_temp_sql_file(ddl, table_name):
    """Create a temporary SQL file with the table DDL, keeping only _ID columns."""
    filtered_ddl = []
    for line in ddl.split('\n'):
        if '_ID' in line.upper() or 'CREATE' in line.upper() or ')' in line:
            filtered_ddl.append(line)

    file_name = os.path.join(OUTPUT_DIR, f"{table_name}.sql")
    with open(file_name, 'w') as f:
        f.write('\n'.join(filtered_ddl))
    return file_name


def run_sql2dbml(sql_file, table_name):
    """Run sql2dbml command and generate DBML file."""
    output_file = os.path.join(OUTPUT_DIR, f"{table_name}.dbml")
    try:
        subprocess.run(['sql2dbml', sql_file, '--snowflake', '-o', output_file], check=True, capture_output=True,
                       text=True)
        return output_file
    except subprocess.CalledProcessError as e:
        logging.error(f"Error processing {table_name}: {e.stderr}")
        return None


def remove_notes_from_dbml(dbml_file):
    """Remove [note: ...] entries from the DBML file."""
    try:
        with open(dbml_file, 'r') as f:
            content = f.read()

        # Remove [note: ...] entries
        content = re.sub(r'\[note:.*?\]', '', content)

        with open(dbml_file, 'w') as f:
            f.write(content)

        logging.info(f"Successfully removed notes from {dbml_file}")
    except Exception as e:
        logging.error(f"Error removing notes from {dbml_file}: {str(e)}")


def combine_dbml_files(dbml_files, output_file):
    """Combine all DBML files into a single file."""
    with open(output_file, 'w') as outfile:
        for dbml_file in dbml_files:
            if dbml_file and os.path.exists(dbml_file):
                with open(dbml_file, 'r') as infile:
                    outfile.write(infile.read())
                    outfile.write('\n\n')
            else:
                logging.warning(f"Skipping non-existent file: {dbml_file}")


def cleanup_files(files):
    """Remove temporary files."""
    for file in files:
        if file and os.path.exists(file):
            try:
                os.remove(file)
            except Exception as e:
                logging.error(f"Error removing file {file}: {str(e)}")


def main():
    try:
        # Ensure the output directory exists
        ensure_directory_exists(OUTPUT_DIR)

        # Read the DDL content from a file
        with open('core_schema_ddl.sql', 'r') as f:
            ddl_content = f.read()

        table_ddls = extract_table_ddl(ddl_content)
        dbml_files = []
        temp_files = []

        for ddl in table_ddls:
            # Extract table name
            table_match = re.search(r'TABLE (\w+)', ddl)
            if not table_match:
                logging.warning(f"Could not extract table name from DDL: {ddl[:100]}...")
                continue
            table_name = table_match.group(1)

            # Create temporary SQL file
            sql_file = create_temp_sql_file(ddl, table_name)
            temp_files.append(sql_file)

            # Run sql2dbml
            dbml_file = run_sql2dbml(sql_file, table_name)
            if dbml_file:
                # Remove notes from the generated DBML file
                remove_notes_from_dbml(dbml_file)
                dbml_files.append(dbml_file)
                temp_files.append(dbml_file)

        # Combine all DBML files
        combined_output_file = os.path.join(OUTPUT_DIR, 'combined_schema.dbml')
        combine_dbml_files(dbml_files, combined_output_file)

        # Cleanup temporary files
        cleanup_files(temp_files)

        print(f"DBML conversion complete. Output file: {combined_output_file}")
        print("Check dbml-conversion.log for any warnings or errors.")

    except Exception as e:
        logging.error(f"An error occurred during the DBML conversion process: {str(e)}")
        print("An error occurred. Please check dbml-conversion.log for details.")


if __name__ == "__main__":
    main()
