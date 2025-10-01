## Import S3 Data To Snowflake

This DAG allows the Data Platform users to import data from S3 to Snowflake by configuring simple parameters by changing the
`config.py` file that can be found in the same directory as this documentation.

### Available File Formats

- PARQUET

ℹ️ To configure the file formats in your ingestion groups, you must use the Enum FileFormats imported in the config.py file, and
in case a desired file format is not available yet, you must contact the data platform team through the `#data-platform-support`
Slack channel to request the new file format integration.

### Configuring a Data Import Job

To add a new data import job to the DAG, you need to go to the `config.py` file and add your configurations. Here, we have two levels
of configurations:

- Existing Import Groups
- New Import Groups

An import group can be understood as a business context to which the data to be imported belongs. So, if you already have an import group in the config JSON, you only need to add the configs related to your data import routine. If it's not available yet, you must create a new dictionary entry and then add your job configs to the list associated with this new key. Below we can see an example:

```
    def get_source_configs():
        """
        This function returns a list of Data Import source configurations
        that will be used to trigger the data import routines.
        """

        return {
            "my_group": [
                {
                    "snowflake_schema": "some-snowflake-schema",
                    "snowflake_table": "some-snowflake-table",
                    "snowflake_stage": "some-stage-name",
                    "snowflake_stage_file_path": "some-path/",
                    "file_format": FileFormats.PARQUET,
                    "overwrite": True
                }
            ]
        }
```

Here in our `get_source_configs` function we have an object containing the `my_group` import group, so, if we want to add a new import that belongs
to the same business context, we can simply add a new entry to this group, having the following result:

```
    def get_source_configs():
        """
        This function returns a list of Data Import source configurations
        that will be used to trigger the data import routines.
        """

        return {
            "my_group": [
                {
                    "snowflake_schema": "some-snowflake-schema",
                    "snowflake_table": "some-snowflake-table",
                    "snowflake_stage": "some-stage-name",
                    "snowflake_stage_file_path": "some-path/",
                    "file_format": FileFormats.PARQUET,
                    "overwrite": True
                },
                {
                    "snowflake_schema": "some-snowflake-schema",
                    "snowflake_table": "some-snowflake-table-2",
                    "snowflake_stage": "some-stage-name-2",
                    "snowflake_stage_file_path": "some-path-2/",
                    "file_format": FileFormats.PARQUET,
                    "overwrite": True
                }
            ]
        }
```

In case we want to add a new data import that belongs to a different business context, we need to add a new
group, and we'd have the following result from the first example:

```
    def get_source_configs():
        """
        This function returns a list of Data Import source configurations
        that will be used to trigger the data import routines.
        """

        return {
            "my_group": [
                {
                    "snowflake_schema": "some-snowflake-schema",
                    "snowflake_table": "some-snowflake-table",
                    "snowflake_stage": "some-stage-name",
                    "snowflake_stage_file_path": "some-path/",
                    "file_format": FileFormats.PARQUET,
                    "overwrite": True
                }
            ],
            "my_group_2": [
                {
                    "snowflake_schema": "some-snowflake-schema-2",
                    "snowflake_table": "some-snowflake-table-2",
                    "snowflake_stage": "some-stage-name-2",
                    "snowflake_stage_file_path": "some-path-2/",
                    "file_format": FileFormats.PARQUET,
                    "overwrite": True
                }
            ]
        }
```

And so far so on for any new groups we might want to add to our data import jobs configuration.

#### Data Import Job Parameters

Within a data import Job configuration, the following parameters are available:

| Attribute | Description | Required | 
|--|--|--|
| snowflake_schema | The target Snowflake schema to which data will be imported. | ✅ |
| snowflake_table | Target Snowflake table to which data will be imported | ✅ |
| snowflake_stage | Snowflake Stage to be used to read data from S3 via Snowflake | ✅ |
| snowflake_stage_file_path | Snowflake stage target data files relative path | ✅ |
| file_format | Source data file format | ✅ |
| overwrite | A boolean flag to indicate if data must be overwritten | ✅ |

#### Important Notes

- For new import groups, you must send a request to `#data-platform-support` channel and ask for a new Snowflake stage creation, providing information like: Your S3 data location, usecase specification, etc. Then, the Data Platform team will provide you a Snowflake stage object name.

- The import job is configured to skip the data import if the staging layer is empty, which avoids losing data available in production, as the job is configured for daily overwrite.