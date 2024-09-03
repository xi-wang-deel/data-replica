-- int_my_sales_audit_requests.sql

{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['hourly']
) }}

with flattened_raw_audits as (
    select
        ra.topic,
        ra.adjustment_type,
        ra.my_sales_snowflake_audit_id,
        ra.uid,
        ra.request_created_at,
        key_values.key as field_changed,
        key_values.value::string as value_changed,
        key_values.seq as input_id
    from {{ ref('stg_deel_public__my_sales_snowflake_audits') }} as ra,

        lateral flatten(input => ra.parsed_meta_data) as key_values
),

dedupe_overwrites as (
-- this is needed for when multiple requests on the same credit and same field changed are approved (not often but could happen) we take only the 
-- latest request as the one to use. Note that it is not valid for additions - any incorrect additions will be deleted and added again
    select
        *,
        coalesce(uid::string, my_sales_snowflake_audit_id::string) as group_id,--needed downstream so we dont group all the additions into one row
        iff(adjustment_type = 'addition', 1, row_number() over (partition by uid, field_changed order by request_created_at desc))
            as dedupe_row_number
    from flattened_raw_audits
),

final as (
    select
        uid,
        {{ dbt_utils.generate_surrogate_key(['group_id']) }} as unique_key,
        topic,
        adjustment_type,
        max(request_created_at) as request_created_at,
        max(case when field_changed = 'crediting_value_rule' then value_changed end) as crediting_value_rule,
        max(case when field_changed = 'organization_id' then value_changed end) as organization_id,
        max(case when field_changed = 'credited_arr' then value_changed end) as credited_arr,
        --  max(case when field_changed = 'crediting_month' then value_changed end) as crediting_month, -- will be added in later
        --  max(case when field_changed = 'credit_at' then value_changed end) as credit_at,
        max(case when field_changed = 'crediting_role' then value_changed end) as crediting_role,
        max(case when field_changed in ('crediting_status', 'credit_status') then value_changed end) as crediting_status,
        max(case when field_changed = 'credited_owner_email' then value_changed end) as credited_owner_email
    from dedupe_overwrites
    where dedupe_row_number = 1 -- only taking the latest approved request
    group by all
)

select * from final
