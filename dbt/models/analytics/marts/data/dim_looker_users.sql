-- dim_looker_users.sql

{{ config(
    materialized = 'table',
    schema = 'data_internal',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['daily'],
    persist_docs = {'relation': true, 'columns': true}
) }}

----------------------
-- importing CTEs

with looker_users as (
    select *
    from {{ ref('int_looker_users') }}
),

looker_user_role_price as (
    select *
    from {{ ref('int_looker_user_role_price') }}
),

deel_org_chart as (
    select *
    from {{ ref('dim_deel_org_chart_relationships') }}
),

final as ( -- join user data with the highest priced role info
    select
        -- IDs
        u.user_id,

        -- Strings
        u.user_email,
        doc.name as user_name,
        doc.job_title as user_job_title,
        doc.department as user_department,
        doc.manager_deel_work_email as manager_email,
        doc.manager_name,
        urp.highest_value_role_name,
        urp.highest_value_role_billing_group,

        -- Numbers
        urp.highest_value_role_price,

        -- Booleans
        u.is_embedded_user,
        u.is_disabled,
        u.is_presumed_looker_employee,
        u.is_verified_looker_employee,

        -- Timestamps
        u.google_login_at,
        u.email_login_at,
        u.saml_login_at,
        u.max_login_at,
        u._fivetran_synced

    from looker_users as u
        left join looker_user_role_price as urp
            on u.user_id = urp.user_id
        left join deel_org_chart as doc
            on u.user_email = doc.deel_work_email
)

select *
from final
