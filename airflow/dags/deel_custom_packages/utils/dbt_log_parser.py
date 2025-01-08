import json
import logging
import os

import pandas as pd
from deel_custom_packages.utils.dbt_manifest_data_model import Manifest

# we need to add pandas to the requirements.txt file

"""
This script is used to parse dbt log files and generate a pandas dataframe containing information about tests/models
that have failed, produced warnings, or had errors. It reads in two files, manifest.json and run_results.json, and
processes them using classes defined in the script. The ManifestProcessor class processes the manifest.json file and
extracts relevant information such as the unique id, node, model owner, slack id, path, and depends on values.
The RunResultsProcessor class processes the run_results.json file and creates a dataframe of the run results with
information such as the unique id, status, timing, result, and message. The JoinDf class then merges these two
dataframes on the unique id column. The resulting dataframe contains information about the failed/warning/error records,
their corresponding model owner, and Slack ID for notifications.
This script is called by instantiating an object of the DbtLogParser class with the file path arguments and then
calling the dbt_log_parser() function, which outputs a dataframe where each row equals a Slack alert to send.
"""

# File Paths for manifest.json and run_results.json
MANIFEST_FILE_PATH = "../../../../dbt/target/manifest.json"
RUN_RESULTS_FILE_PATH = "../../../../dbt/target/run_results.json"


# Class to process data from imported Manifest class
class ManifestProcessor:
    def __init__(self, data, groups):
        self.data = data
        self.groups = groups

    def process_manifest(self):
        # Create a DataFrame from the data
        df = pd.DataFrame(self.data)

        # Extract Data owners (Slack Group IDs) from group config
        team_groups = {}
        for group in self.groups:
            slack_group_id = getattr(group["owner"], "slack_group_id", None)
            slack_id = None if slack_group_id == "TBD" else f"<!subteam^{slack_group_id}>"
            team_groups[group["name"]] = slack_id

        # Assign the extracted values to new columns in the DataFrame
        df["model_owner"] = df["group"].map(team_groups).fillna(df["group"])
        df["depends_on"] = df["depends_on"].apply(
            lambda x: x[0] if len(x) > 0 else None
        )

        # Select only the desired columns from the DataFrame
        df2 = df[["unique_id", "node", "model_owner", "slack_id", "path", "depends_on"]]

        # Returns the parsed Manifest file, with the 5 cols defined above
        return df2

    def lookup_related_node_for_tests(self, df2):
        for index, row in df2.iterrows():
            if row["unique_id"].startswith("test"):
                depends_on_row = df2.loc[df2["unique_id"] == row["depends_on"]]
                try:
                    slack_id = depends_on_row.iloc[0]["slack_id"]
                    df2.at[index, "slack_id_2"] = str(slack_id)
                except IndexError:
                    pass
        return df2


# Class to parse the run_results file from dbt
class RunResultsProcessor:
    def __init__(self, file_path, notification_status=["fail", "warn", "error"]):
        self.file_path = file_path
        self.notification_status = notification_status
        self.result_columns = [
            'node',
            'status',
            'timing',
            'result',
            'message',
            'process_type',
            'schema_name',
            'object_name',
            'clean_node_name'
        ]

    def parse_data(self):
        with open(self.file_path) as f:
            data = json.load(f)

        # Empty list to write parsed data into
        rows = []

        # Iterate over the rows of the results and create a dictionary for each row
        for row in data["results"]:
            row_dict = {
                "node": row["unique_id"],
                "status": row["status"],
                "timing": row["timing"],
                "result": row["failures"],
                "message": row["message"]
            }

            # Add the row dictionary to the list
            rows.append(row_dict)

        # Create dataframe from rows list
        df = pd.DataFrame(data=rows, columns=self.result_columns)

        return df

    def process_data(self):
        # Call parse_data to get the parsed data as a DataFrame
        df = self.parse_data()

        if len(df) > 0:
            # Count the rows where status is 'skipped'
            skipped_count = df[df['status'] == 'skipped'].shape[0]

            # Split node and create 3 new fields based on split node (unique_id)
            df2 = df["node"].str.split(".", expand=True)
            df["process_type"] = df2[0]
            df["schema_name"] = df2[1]
            df["object_name"] = df2[2]
            df["clean_node_name"] = df.apply(
                lambda row: ".".join(
                    [row["process_type"], row["schema_name"], row["object_name"]]
                ),
                axis=1,
            )
            df["models_skipped"] = skipped_count

        # Filter to just failures / warn statuses in run log
        df_flagged = df[df.status.isin(self.notification_status)]

        return df_flagged


# Class to Join dataframes
# I need to rewrite this class to account for joining on depends on for test failures
class JoinDf:
    def __init__(self, df1, df2, invocation_id):
        self.df1 = df1
        self.df2 = df2
        self.invocation_id = invocation_id

    # C06BXR86VJ7 refers to the Data Pipeline Error Alerts Channel
    def send_failures_to_default_slack_id(self, df, default_slack_id: str = "C06BXR86VJ7"):

        # Extract Slack Channel ID to send alert to
        # Only specify Slack Channel ID for dbt tests with status = 'warn'.
        # All other instances are routed to the Pipeline Error Alerts channel.
        df["slack_id"] = df.apply(lambda row: row["slack_id"]
                                  if row["status"] == 'warn' and row["slack_id"] is not None
                                  else default_slack_id, axis=1)

        return df

    def join_dataframes(self, failures_to_default_slack_id: bool = True):
        df = pd.merge(self.df1, self.df2, left_on="node", right_on="unique_id")

        if failures_to_default_slack_id:
            df = self.send_failures_to_default_slack_id(df)

        df = df.iloc[:, [8, 14, 1, 3, 4, 5, 15, 12, 13, 9]]

        df["invocation_id"] = self.invocation_id

        return df


# main function to execute above classes and functions
class DBTLogParser:
    def __init__(self, manifest_file_path, run_results_file_path):
        self.manifest_file_path = manifest_file_path
        self.run_results_file_path = run_results_file_path

    def dbt_log_parser(self):
        logging.info("Parsing Manifest and run_results!")

        if not os.path.exists(self.manifest_file_path):
            raise RuntimeError(
                f"The manifest file was not found at {self.manifest_file_path}, "
                "it usually happens when the dbt model was not executed, "
                "please check the execution logs."
            )

        with open(self.manifest_file_path) as fh:
            data = json.load(fh)

        invocation_id = data.get("metadata", {}).get("invocation_id", None)

        # manifest.json actions
        m = Manifest(**data)
        m2 = [
            {
                "node": node,
                "description": n.description,
                "path": n.path,
                "unique_id": n.unique_id,
                "depends_on": n.depends_on.nodes,
                "group": n.group,
                "slack_id": n.meta.get('slack_channel_id', None)
            }
            for node, n in m.nodes.items()
        ]

        groups = [
            {
                "name": n.name,
                "owner": n.owner,
            }
            for n in m.groups.values()
        ]

        processor = ManifestProcessor(m2, groups)
        manifest_result = processor.process_manifest()
        lookup_result = processor.lookup_related_node_for_tests(manifest_result)

        # run_results.json actions
        rr_processor = RunResultsProcessor(self.run_results_file_path)
        rr_result = rr_processor.process_data()

        # join run result df and manifest df
        j = JoinDf(rr_result, lookup_result, invocation_id)
        final_df = j.join_dataframes()

        if final_df.empty:
            logging.info("No errors on the run_results!!")
        return final_df


if __name__ == "__main__":
    parser = DBTLogParser(MANIFEST_FILE_PATH, RUN_RESULTS_FILE_PATH)
    data = parser.dbt_log_parser()
    print(data.to_markdown())
