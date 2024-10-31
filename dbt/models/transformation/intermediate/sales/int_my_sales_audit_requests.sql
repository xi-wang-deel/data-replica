-- int_my_sales_audit_requests.sql

{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['hourly']
) }}

{% set fields_changed = ["crediting_value_rule", "organization_id", 
"credited_arr", "credit_at", "crediting_month", "product_credit_type", 
"credited_owner_email", "first_payment_date", "opportunity_id",
"signed_date", "product_name_sfdc", "year_1", "year_2", "year_3", "year_4", "year_5", "is_credited"] %}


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

email_data as ( -- pulling out only the email data to flatten and then bring back and join to the other columns later
    select
        uid,
        my_sales_snowflake_audit_id,
        group_id,
        field_changed::string as field_changed,
        try_parse_json(value_changed) as value_changed
    from dedupe_overwrites
    where field_changed = 'credited_split_owner_email'
),

emails_flattened as (

    select
        e.*,
        p.key as credited_owner_email,
        p.value::string as split_percentage
    from email_data as e,
        lateral flatten(input => e.value_changed) as p
),

pivoted_data as (
    select
        uid,
        topic,
        adjustment_type,
        group_id,
        max(request_created_at) as request_created_at,
        {% for field_changed in fields_changed %}
            max(case when field_changed = '{{ field_changed }}' then value_changed end) as {{ field_changed }},
        {% endfor %}
        max(case when field_changed in ('credit_status', 'crediting_status') then value_changed end) as crediting_status -- this is singled out due to the duplicated column names in the UI. Will be removed once this is fixed
    from dedupe_overwrites
    where dedupe_row_number = 1 -- only taking the latest approved request
    group by all
),

final as (
    select
        pd.* exclude (credited_owner_email, group_id),
        coalesce(ef.credited_owner_email, pd.credited_owner_email) as credited_owner_email,
        coalesce(ef.split_percentage / 100, 1) as split_proportion,
        -- split rank is used downstream to assign UIDs to the additional rows created for split credits
        dense_rank() over (partition by pd.group_id order by ef.split_percentage, ef.credited_owner_email) as split_credit_rank,
        {{ dbt_utils.generate_surrogate_key(['pd.group_id', 'split_credit_rank']) }} as unique_key
    from pivoted_data as pd
        left join emails_flattened as ef
            on pd.group_id = ef.group_id
)

select * from final
