-- stg_ddd_l2__worker_profile

{%- set config_params = dynamic_table_config(
    schema_name='int_ddd_people',
    tags_list=['ddd_dynamic', 'worker_change_logs'],
    target_lag_value='downstream'
) -%}

{{ config(**config_params) }}

with changed as (
    select
        legal_middle_name,
        _processing_timestamp,
        slack_user_id,
        employments,
        _source_schema,
        legal_first_name,
        _version,
        general,
        display_name,
        personal,
        organization,
        preferred_last_name,
        _transaction_id,
        legal_last_name,
        internal,
        _source_ts_ms,
        preferred_first_name,
        _id,
        id,
        eligibilities,
        kyc,
        app_experience,
        worker_relations,
        ooo,
        account_information,
        org_structures,
        _changed as changed_array,
        'update' as action_type
    from landing.ddd_l2.worker_profile_v2_changed
),

created as (
    select
        cast(null as string) as legal_middle_name,
        _processing_timestamp,
        cast(null as string) as slack_user_id,
        cast(null as variant) as employments,
        _source_schema,
        cast(null as string) as legal_first_name,
        _version,
        cast(null as variant) as general,
        cast(null as string) as display_name,
        cast(null as variant) as personal,
        cast(null as variant) as organization,
        cast(null as string) as preferred_last_name,
        _transaction_id,
        cast(null as string) as legal_last_name,
        cast(null as variant) as internal,
        _source_ts_ms,
        cast(null as string) as preferred_first_name,
        _id,
        cast(id as string) as id,
        cast(null as variant) as eligibilities,
        cast(null as variant) as kyc,
        cast(null as variant) as app_experience,
        cast(null as variant) as worker_relations,
        cast(null as variant) as ooo,
        cast(null as variant) as account_information,
        cast(null as variant) as org_structures,
        cast(null as variant) as changed_array,
        'create' as action_type
    from landing.ddd_l2.worker_profile_v2_created
),

destroyed as (
    select
        cast(null as string) as legal_middle_name,
        _processing_timestamp,
        cast(null as string) as slack_user_id,
        cast(null as variant) as employments,
        _source_schema,
        cast(null as string) as legal_first_name,
        _version,
        cast(null as variant) as general,
        cast(null as string) as display_name,
        cast(null as variant) as personal,
        cast(null as variant) as organization,
        cast(null as string) as preferred_last_name,
        _transaction_id,
        cast(null as string) as legal_last_name,
        cast(null as variant) as internal,
        _source_ts_ms,
        cast(null as string) as preferred_first_name,
        _id,
        cast(id as string) as id,
        cast(null as variant) as eligibilities,
        cast(null as variant) as kyc,
        cast(null as variant) as app_experience,
        cast(null as variant) as worker_relations,
        cast(null as variant) as ooo,
        cast(null as variant) as account_information,
        cast(null as variant) as org_structures,
        cast(null as variant) as changed_array,
        'delete' as action_type
    from landing.ddd_l2.worker_profile_v2_destroyed
),

unioned as (
    select * from changed
    union all
    select * from created
    union all
    select * from destroyed
),

final as (
    select
        -- Primary Key
        id as worker_profile_id,
        internal['hris_profile_id']::text as hris_profile_id,
        action_type,

        -- IDs
        _id,
        _transaction_id as transaction_id,
        slack_user_id,
        general['workerId']::text as worker_id,
        organization['id']::text as organization_id,

        -- Strings
        general['workerStatus']::text as worker_status,
        general['workerHiringType']::text as hiring_type,
        _version as version,
        legal_first_name,
        legal_middle_name,
        legal_last_name,
        concat(preferred_first_name, ' ', preferred_last_name) as preferred_full_name,
        preferred_first_name,
        preferred_last_name,
        display_name,
        general['timezone']::text as timezone,
        general['workEmail']::text as work_email,
        personal['personalEmail']::text as personal_email,
        personal['nationalities'][0]['code']::text as nationality_country_code,
        personal['nationalities'][0]['name']::text as nationality_country_name,
        personal['contractorLegalEntity']['name']::text as contractor_legal_entity_name,
        personal['contractorLegalEntity']['type']::text as contractor_legal_entity_type,


        -- Numerics
        general['directReportsCount']::numeric as direct_reports_count,

        -- Booleans

        -- Dates
        general['startDate']::date as start_date,
        personal['dateOfBirth']::date as date_of_birth,

        -- Timestamps
        _processing_timestamp as processing_timestamp,
        _source_ts_ms as source_system_timestamp,

        -- Semi-structured data

        -- Other
        employments,
        kyc,
        ooo,
        general,
        internal,
        eligibilities,
        organization,
        personal,
        org_structures,
        worker_relations,
        account_information,
        changed_array

    from unioned
)

select *
from final
