-- stg_salesforce_deel__enrichment_override.sql

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
) }}

with final as (
    select
        id as override_id,
        owner_id as override_owner_id,
        name as override_name,
        created_date as override_created_date,
        created_by_id as override_created_by_id,
        override_reason_c as override_reason,
        override_type_c as override_type,
        account_c as override_account_id,
        override_description_c as override_description,
        override_timestamp_c as override_timestamp,
        override_value_c as override_new_value,
        previous_value_c as override_old_value

    from
        {{ source('salesforce','enrichment_override_c') }}
    where
        not _fivetran_deleted
        and not is_deleted
)

select * from final
