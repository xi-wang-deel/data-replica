-- dim_deel__consolidated_comp

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'admin',
    tags = ['people']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        replace(nullif("MID (USD)", ''), ',', '')::float as compensation_mid_value,
        -- "HYBRID?",

        -- Strings
        -- "2023 TOTAL VARIABLE PAYOUT (IN USD)",
        -- "2024 PAYOUT AS A % OF BASE",
        -- "2024 TOTAL VARIABLE PAYOUT (IN USD)",
        -- "ACQUIRED ORG",
        -- "ACQUISITION START DATE",
        -- "ANNUAL COMPENSATIONn(LOCAL)",
        -- "ANNUAL COMPENSATIONn(USD)",
        -- "ASSIGNED HRBP" as hrbp,
        -- "CITY",
        replace(nullif("COMMISSION SPLIT %", ''), '%', '')::float as commission_split_percentage,
        "EEO CATEGORY" as eeo_category,
        -- "COMPA RATIO",
        -- "COUNTRY",
        -- "CURRENCY",
        -- "CURRENT EQUITY TARGET",
        -- "DEPARTMENT",
        -- "DEPARTMENT HEAD",
        -- "DEPARTMENT TIER",
        -- "EMPLOYER COST",
        -- "EMPLOYMENT STATUS",
        -- "EMPLOYMENT TYPE",
        -- "END DATE",
        "EQUITY LEVEL" as equity_level,
        -- "FX RATE",
        -- "HYBRID?",
        -- "IS ACCREDITED INVESTOR",
        -- "IS REHIRE",
        -- "IS A MANAGER?",
        -- "JOB FAMILY",
        "JOB LEVEL" as job_level,
        "JOB LEVEL DESCRIPTION" as job_level_description,
        "JOB LEVEL NUMBER" as job_level_number,
        -- "JOB PROFILE (RANGES SHEET)",
        "JOB PROFILE MAPPING" as job_profile_mapping,
        -- "JOB TITLE",
        -- "JOB TITLES NOT USED MAPPING",
        -- "LEGAL FULL NAME",
        -- "MANAGER",
        -- "MANAGER ROUTE",
        -- "MANAGER'S EMAIL",
        -- "OTEn(LOCAL)",
        -- "OTEn(USD)",
        -- "ON-TARGET COMMISSIONn(LOCAL)",
        -- "ON-TARGET COMMISSIONn(USD)",
        -- "PERSONAL EMAIL",
        -- "PREFERRED NAME",
        -- "REGION",
        -- "START DATE",
        -- "STATE",
        -- "TARGET ANNUAL BONUSn(LOCAL)",
        -- "TARGET ANNUAL BONUSn(USD)",
        -- "TARGET ANNUAL BONUS %",
        -- "TEAMS",
        -- "TERMINATION REASON",
        -- "TERMINATION TYPE",
        -- "TIER",
        -- "WC CODE",
        -- "WORK EMAIL",
        nullif("WORKER #", '')::float as worker_id
        -- "_ROW",
        -- "INSERTED_AT",

        -- Numerics
        -- _row,

        -- Booleans

        -- Dates

        -- Timestamps
        -- inserted_at

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'consolidated_comp') }}
)

select *
from final
where worker_id is not null
