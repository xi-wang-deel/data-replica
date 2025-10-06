-- int_2fa_enforcements.sql

{{ config(
    materialized = 'table',
    schema = 'platform',
    tags = ['bi_daily']
) }}

with role_enforcements as ( /* enforcements to roles */

    select
        role_setting_id,
        role_id,
        organization_id,
        is_2fa_enforced,
        is_most_recent_version,
        role_setting_created_at,
        role_setting_updated_at,
        valid_from,
        valid_to

    from {{ ref('stg_deel_public__organization_role_settings') }}

),

roles as (

    select
        role_id,
        role_name,
        role_scope
    from {{ ref('stg_deel_public__roles') }}

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['role_enforcements.role_setting_id', 'role_enforcements.valid_from']) }} as unique_key,
        role_enforcements.role_setting_id,
        role_enforcements.role_id,
        role_enforcements.organization_id,

        roles.role_name,
        roles.role_scope,

        role_enforcements.is_2fa_enforced,
        role_enforcements.is_most_recent_version,

        role_enforcements.role_setting_created_at,
        role_enforcements.role_setting_updated_at,
        role_enforcements.valid_from,
        role_enforcements.valid_to

    from role_enforcements
        inner join roles
            on role_enforcements.role_id = roles.role_id

)

select *
from final
