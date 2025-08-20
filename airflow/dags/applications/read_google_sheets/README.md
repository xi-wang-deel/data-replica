# Google Sheets Ingestion README

This document outlines the process for configuring Google Sheets ingestion using a configuration file `config.yaml` in this folder. The ingestion process pulls data from specified Google Sheets and loads it into a destination table based on the provided settings.

## Prerequisites

- Service Account Access: The Google Sheet must be shared with the service account used for ingestion, with at least read access to the sheet. The service account email is `data-service-account-deel-com@data-platform-458309.iam.gserviceaccount.com
`

- Named Range: Verify that the data to be ingested has a named range.

- Valid Owner: The owner field must match an owner defined in `dbt/groups.yml`.

- Valid Schedule: The schedule field must use one of the allowed values: MINUTES_15, MINUTES_30, HOURS_01, HOURS_02, HOURS_03, HOURS_06, HOURS_12, or DAYS_01.



## Configuration File

The ingestion process is driven by a YAML configuration file with the following required fields:

- **table_name**: The name of the destination table where the data will be ingested.
- **sheet_url**: The URL of the Google Sheet to be ingested. This is preferably the link of the worksheet with the data to be ingested.
- **named_range**: The named range within the Google Sheet to ingest data from.
- **schedule**: The ingestion schedule. Must be one of the following: `MINUTES_15`, `MINUTES_30`, `HOURS_01`, `HOURS_02`, `HOURS_03`, `HOURS_06`, `HOURS_12`, `DAYS_01`.
- **owner**: The owner of the ingestion, as defined in `dbt/groups.yml`.

### Example Configuration

```yaml
table_name: safeguard_policy_cyles
sheet_url: https://docs.google.com
named_range: FivetranIngestion
schedule: HOURS_06
owner: payroll
```
Once done, share PR with the @data-platform-oncall-engineers 


### Adhoc runs
If needed, we have the [read_google_sheets_adhoc](https://airflow-webserver.prod.deel/dags/read_google_sheets_adhoc/grid).
This DAG allows us to refresh existing google sheets integrations or to create new adhoc integrations. See the DAG docs
for more details.

### Pausing and deleting ingestions
Once created, an ingestion can be paused by adding `enabled: false` in the config. When this is done, the config is slipped when parsing configs to be ingested.
Once we no longer need an ingestion, we can delete the config and the destination table will be dropped in the next run.


## Notes
We have CI Tests will check that
- The service account can connect to the sheet
- The sheet URL points to a specific worksheet
- The given named range exists in the data
