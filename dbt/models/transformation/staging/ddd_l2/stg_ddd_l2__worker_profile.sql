-- stg_ddd_l2__worker_profile

{%- set config_params = dynamic_table_config(
    schema_name='int_ddd_people',
    tags_list=['ddd_dynamic', 'worker_change_logs'],
    target_lag_value='downstream'
) -%}

{{ config(**config_params) }}

with changed as (
    select
        _transaction_id,
        _id,
        id,
        _version,
        _source_schema,
        _source_ts_ms,
        _processing_timestamp,
        'update' as action_type,
        _changed as changed_array,
        before,
        after,
        after['legalFirstName']::text as legal_first_name,
        after['legalMiddleName']::text as legal_middle_name,
        after['legalLastName']::text as legal_last_name,
        after['slackUserId']::text as slack_user_id,
        after['displayName']::text as display_name,
        after['preferredFirstName']::text as preferred_first_name,
        after['preferredLastName']::text as preferred_last_name,

        after['internal'] as internal,
        after['general'] as general,
        after['employments'] as employments,
        after['personal'] as personal,
        after['eligibilities'] as eligibilities,
        after['kyc'] as kyc,
        after['appExperience'] as app_experience,
        after['organization'] as organization,
        after['workerRelations'] as worker_relations,
        after['ooo'] as ooo,
        after['accountInformation'] as account_information,
        after['orgStructures'] as org_structures,
        after['workLocation'] as work_location
    from landing.ddd_l2.worker_profile_v2_changed
),

created as (
    select
        _transaction_id,
        _id,
        id,
        _version,
        _source_schema,
        _source_ts_ms,
        _processing_timestamp,
        'create' as action_type,
        cast(null as variant) as changed_array,
        cast(null as variant) as before,
        after,
        after['legalFirstName']::text as legal_first_name,
        after['legalMiddleName']::text as legal_middle_name,
        after['legalLastName']::text as legal_last_name,
        after['slackUserId']::text as slack_user_id,
        after['displayName']::text as display_name,
        after['preferredFirstName']::text as preferred_first_name,
        after['preferredLastName']::text as preferred_last_name,

        after['internal'] as internal,
        after['general'] as general,
        after['employments'] as employments,
        after['personal'] as personal,
        after['eligibilities'] as eligibilities,
        after['kyc'] as kyc,
        after['appExperience'] as app_experience,
        after['organization'] as organization,
        after['workerRelations'] as worker_relations,
        after['ooo'] as ooo,
        after['accountInformation'] as account_information,
        after['orgStructures'] as org_structures,
        after['workLocation'] as work_location
    from landing.ddd_l2.worker_profile_v2_created
),

unioned as (
    select * from changed
    union all
    select * from created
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
        before,
        after,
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
        work_location,
        changed_array

    from unioned
)


select *
from final
-- deduplication is needed here as the merge job only ensures at-least-once guarantee per row
qualify row_number() over (partition by worker_profile_id, source_system_timestamp, changed_array order by processing_timestamp desc) = 1
