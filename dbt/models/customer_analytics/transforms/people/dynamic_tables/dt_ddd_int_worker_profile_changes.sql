-- dt_ddd_int_worker_profile_changes.sql

{%- set config_params = dynamic_table_config(
    schema_name='int_ddd_people',
    tags_list=['ddd_dynamic', 'worker_change_logs'],
    target_lag_value='downstream'
) -%}

{{ config(**config_params) }}

with changed_records as (
    select
        worker_profile_id,
        source_system_timestamp,
        organization['id']::string as organization_id,

        slack_user_id,
        action_type,
        preferred_first_name,
        preferred_last_name,
        display_name,
        legal_first_name,
        legal_middle_name,
        legal_last_name,
        worker_status,
        hiring_type,
        preferred_full_name,
        timezone,
        work_email,
        personal_email,
        nationality_country_code,
        nationality_country_name,
        contractor_legal_entity_name,
        contractor_legal_entity_type,

        personal,
        organization,
        employments,
        general,
        eligibilities,
        kyc,
        worker_relations,
        ooo,
        account_information,
        org_structures

    from {{ ref('stg_ddd_l2__worker_profile') }}
    qualify row_number() over (
        partition by
            worker_profile_id,
            slack_user_id,
            action_type,
            preferred_first_name,
            preferred_last_name,
            display_name,
            legal_first_name,
            legal_middle_name,
            legal_last_name,
            worker_status,
            hiring_type,
            preferred_full_name,
            timezone,
            work_email,
            personal_email,
            nationality_country_code,
            nationality_country_name,
            contractor_legal_entity_name,
            contractor_legal_entity_type,
            sha2(personal::string, 256),
            sha2(organization::string, 256),
            sha2(employments::string, 256),
            sha2(general::string, 256),
            sha2(eligibilities::string, 256),
            sha2(kyc::string, 256),
            sha2(worker_relations::string, 256),
            sha2(ooo::string, 256),
            sha2(account_information::string, 256),
            sha2(org_structures::string, 256)
        order by source_system_timestamp
    ) = 1
)

select *
from changed_records
