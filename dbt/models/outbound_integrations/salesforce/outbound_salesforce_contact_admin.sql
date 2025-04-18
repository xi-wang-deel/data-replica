-- outbound_salesforce_contact_admin.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'outbound_salesforce',
    on_schema_change = 'sync_all_columns',
    tags = ['salesforce']
) }}

with salesforce_contacts as (
    select {{ dbt_utils.generate_surrogate_key(['account_id', 'email']) }} as unique_key
    from {{ ref('stg_salesforce_deel__contacts') }}
),

admin_profiles as (
    select
        -- hashed ID for email + account_id
        {{ dbt_utils.generate_surrogate_key(['sa.sf_account_id', 'ip.email']) }} as unique_key,
        sa.sf_account_id as account_id,
        sda.account_owner_id,
        ip.profile_id,
        ip.first_name,
        ip.last_name,
        ip.email,
        ip.phone_number,
        ip.job_title,
        ip.poc_type,
        case
            when ip.org_role_latest = 'ORGANIZATION_ADMIN' then 'Deel Admin - Organization Admin'
            else 'Deel Admin - Other'
        end as contact_source,
        'Customer' as status,
        'Deel-Admin' as lead_source,
        current_timestamp as updated_at
    from {{ ref('int_profile') }} as ip
        inner join {{ ref('stg_deel_public__salesforce_accounts') }} as sa
            on ip.last_organization_id = sa.organization_id
        inner join {{ ref('stg_salesforce_deel__accounts') }} as sda
            on sa.sf_account_id = sda.account_id
    where
        ip.profile_type = 'client'
        and sa.sf_account_id is not null
        and ip.email not like '%archived'
    qualify row_number() over (partition by sa.sf_account_id, ip.email order by ip.created_at asc) = 1
),

final as (
    select ap.*
    from
        admin_profiles as ap
        left join salesforce_contacts as sc
            on ap.unique_key = sc.unique_key
    where sc.unique_key is null
)

select * from final
