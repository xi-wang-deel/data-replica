# Salary Insights Outbound Integration

Unloads Salary Insights data to an S3 location

## Contact Person

Moris Moysis - Data Scientist

Julien Denes - Senior Data Scientist

Anthony Li - Data Science Manager


## Vendor POC

_NA_


## Team Slack Channel

Project slack channel (restricted access) #salary-insights-watercooler


## Integration


### What is the purpose behind integrating this tool/data?

We are developing a tool which gathers Deel salary values for different jobs and countries and creates statistical measures (e.g d1, median, d9). The pipeline was created by the AI Team, is run every month and sits in GitHub Repository ai-projects. The end result is written in 4 different tables in Snowflake. We require export to an s3 bucket for engineering to pull data from, in a similar setup to other Data Science/AI project `fincrime_multiple_profiles`

Engineering would unload this data and use it to display the salary stats.

Product stakeholder: Nirali Zaveri


### Data Resources

The data sits in tables which are currently saved in: 



* `Transformation.dbt_machine_learning.salary_insights - Includes the main data output`

    ```
    TRANSFORMATION.DBT_MACHINE_LEARNING.SALARY_INSIGHTS (
    	JOB_TITLE VARCHAR(16777216),
    	COUNTRY VARCHAR(16777216),
    	SENIORITY_LEVEL NUMBER(38,0),
    	CURRENCY VARCHAR(16777216),
    	CONFIDENCE VARCHAR(16777216),
    	MEDIAN FLOAT,
    	D1 FLOAT,
    	D9 FLOAT,
    	DECILES VARIANT,
    	HISTOGRAM VARIANT,
    	ORIGINAL_SALARY_COUNT NUMBER(38,0),
    	COMBINED_SALARY_COUNT NUMBER(38,0),
    	INFERENCE VARCHAR(16777216),
    	CALCULATED_AT VARCHAR(16777216),
    	SAVED_AT TIMESTAMP_NTZ(9)
    )

    ```


* `Transformation.dbt_machine_learning.salary_quarterly_trends - Includes quarterly trends for active salary contracts for two years.`

    ```
    TRANSFORMATION.DBT_MACHINE_LEARNING.SALARY_QUARTERLY_TRENDS (
    	COUNTRY VARCHAR(16777216),
    	JOB_TITLE VARCHAR(16777216),
    	SENIORITY_LEVEL NUMBER(38,0),
    	YEAR NUMBER(38,0),
    	QUARTER NUMBER(38,0),
    	MEDIAN_SALARY FLOAT,
    	DATA_POINTS NUMBER(38,0),
    	SAVED_AT TIMESTAMP_NTZ(9)
    )

    ```


* `Transformation.dbt_machine_learning.last_month_active_contracts - Includes the count of active contracts started last month`

    ```
    TRANSFORMATION.DBT_MACHINE_LEARNING.LAST_MONTH_ACTIVE_CONTRACTS (
    	COUNTRY VARCHAR(16777216),
    	JOB_TITLE VARCHAR(16777216),
    	SENIORITY_LEVEL NUMBER(38,0),
    	COUNT NUMBER(38,0),
    	SAVED_AT TIMESTAMP_NTZ(9)
    )

    ```


* `Transformation.dbt_machine_learning.all_active_contracts_org - Includes the count of active contracts at organization level`

    ```
    TRANSFORMATION.DBT_MACHINE_LEARNING.ALL_ACTIVE_CONTRACTS_ORG (
    	COUNTRY VARCHAR(16777216),
    	JOB_TITLE VARCHAR(16777216),
    	SENIORITY_LEVEL NUMBER(38,0),
    	ORGANIZATION_ID FLOAT,
    	COUNT NUMBER(38,0),
    	SAVED_AT TIMESTAMP_NTZ(9)
    )

    ```



### Security and Permissions

Engineering and in particular Ash Rhazaly and Ilham Imaduddin will need access.


### Timeline

Product integration is due for the end of next week, ideally done by then.  This process has been used for a previous Data Science/ AI project and we should be able to leverage the setup.
