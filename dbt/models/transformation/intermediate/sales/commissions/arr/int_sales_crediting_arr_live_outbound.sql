-- int_sales_crediting_arr_live_outbound.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['hourly']
) }}

{% set relation_exists = load_relation(this) is not none %}

/*
* In this model creates a flag to assign the records that should go to the outbound table
* Once we're past the 3rd business day, all records of the previous month should stop updating
* therefore it filters then out if we're past the 3rd business day
* Also, once past the 3rd business day any record that might get updated from a prior month
* to the current one needs to be ignored from this table
*/

with
third_business_day as ( -- This CTE retrieves the 3rd business day of the current month
    select dateadd(day, seq4(), date_trunc(month, current_date)) as third_business_day
    from table(generator(rowcount => 31)) -- This creates a table with the month's days
    where dayofweekiso(third_business_day) not in (6, 7) -- Get only weekdays
    qualify row_number() over (order by third_business_day) = 3 -- Get the 3rd business day
),

outbound_arr as ( -- This CTE selects the required columns and only the latest record of each uid in the snapshot
    select
        uid,
        crediting_date,
        crediting_month,
        company_name,
        crediting_owner_type,
        crediting_owner_id,
        organization_id,
        contract_id,
        contract_category,
        crediting_value_rule,
        revenue_stream_id,
        crediting_window_start,
        crediting_window_end,
        crediting_mrr,
        crediting_arr,
        crediting_owner_name,
        crediting_owner_email,
        crediting_owner_manager,
        crediting_role,
        crediting_owner_job_title,
        lower(crediting_status) as crediting_status, -- needs to be lower case as requested by engineers
        is_primary_territory,
        is_admin_synced,
        is_credited,
        dbt_valid_from as updated_at,
        iff(dbt_valid_to is not null, true, false) as is_deleted_uid
    from {{ ref('export_deel_snowflake__sales_crediting_arr_live') }}
    qualify (row_number() over (partition by uid order by dbt_valid_from desc) = 1) -- this is used to pull in the updated and deleted uids
),

final as ( -- CTE that defines which records should be sent out to the outbound table
    select
        arr.*,
        case
            {% if relation_exists %} -- Adds this condition if table already exists in DB
                when old.crediting_month < arr.crediting_month and current_date > tbd.third_business_day
                    then false
            {% endif %}
            when arr.crediting_month = date_trunc('month', current_date) - interval '1 month' and current_date <= tbd.third_business_day
                then true
            when arr.crediting_month = date_trunc('month', current_date)
                then true
            else false
        end as is_included_in_outbound
    from outbound_arr as arr
        {% if relation_exists %} -- Only perform this join if table already exists in DB
            left join {{ this }} as old -- used to check the existing crediting month before update
                on arr.uid = old.uid
        {% endif %}
        cross join third_business_day as tbd
)

select * from final
