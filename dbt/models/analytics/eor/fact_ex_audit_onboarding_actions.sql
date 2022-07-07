{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

with ex_users as (
    select u.email
    from {{ ref('zd_groups_members') }} gm
    left join {{ ref('zd_users') }} u on u.id = gm.user_id
    where gm.group_name ilike '%Employee Experience%'
    group by 1
),

additional_info_reviewed as (
    select
        'additional_info_reviewed' as action_type,
        a.*
    from {{ source('public', 'audit_cdc') }} a
    where a.old_status = 'under_review'
        and a.new_status = 'waiting_for_employee_contract'
),

ea_sent as (
    select
        'ea_sent' as action_type,
        a.*
    from {{ source('public', 'audit_cdc') }} a
    where a.old_status = 'waiting_for_employee_contract'
        and a.new_status = 'waiting_for_employee_sign'
),

country_checks as (
    select
        'country_checks' as action_type,
        a.*
    from {{ source('public', 'audit_cdc') }} a
    where a.old_country_specific_check_items_done = false
        and a.new_country_specific_check_items_done = true
),

merged_results as (
    select * from additional_info_reviewed
    union all
    select * from ea_sent
    union all
    select * from country_checks
)

select
    {{ dbt_utils.surrogate_key(['mr.action_type', 'mr.id', 'mr.updated_at']) }} as unique_key,
    mr.action_type,
    mr.id as contract_id,
    mr.admin_user as user_email,
    mr.old_status as old_contract_status,
    mr.new_status as new_contract_status,
    mr.old_country_specific_check_items_done,
    mr.new_country_specific_check_items_done,
    mr.updated_at
from merged_results mr
join ex_users on ex_users.email = mr.admin_user
