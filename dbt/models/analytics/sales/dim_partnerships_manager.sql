{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "sales",
    tags = ["salesforce"]
) }}

select distinct
    asa.partner_ref_code,
    asa.partner_channel,
    asa.partner_type,
    asu.user_name as partnerships_manager
from
    {{ ref('active_salesforce_accounts') }} as asa
    left join {{ ref('active_salesforce_users') }} as asu
        on asa.owner_id = asu.user_id
where asa.account_type = 'Partner'
    and asa.partner_ref_code is not null
    and asu.title = 'Partnerships Manager'
    and asu.is_active = true
qualify row_number() over (partition by asa.partner_ref_code order by asa.created_date desc) = 1