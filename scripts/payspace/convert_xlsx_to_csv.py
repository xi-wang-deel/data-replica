import os
import pandas as pd


def convert_xlsx_to_csv(input_dir, output_dir):
    # Create the output directory if it doesn't exist
    if not os.path.exists(output_dir):
        os.makedirs(output_dir)

    # Iterate through all files in the input directory
    for filename in os.listdir(input_dir):
        if filename.endswith(".xlsx"):
            # Construct full file paths
            xlsx_path = os.path.join(input_dir, filename)
            csv_filename = os.path.splitext(filename)[0] + ".csv"
            csv_path = os.path.join(output_dir, csv_filename)

            # Read the Excel file
            df = pd.read_excel(xlsx_path)

            # Write to CSV
            df.to_csv(csv_path, index=False)
            print(f"Converted {filename} to {csv_filename}")


if __name__ == "__main__":
    # Specify input and output directories
    input_directory = "/Users/elijahevans/PycharmProjects/data/scripts/payspace_xlsx"
    output_directory = (
        "/Users/elijahevans/PycharmProjects/data/dbt/data/payspace_historicals_clean/v2"
    )

    convert_xlsx_to_csv(input_directory, output_directory)
