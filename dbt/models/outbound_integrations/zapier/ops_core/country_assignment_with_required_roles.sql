-- country_assignment_with_required_roles.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'zapier',
    tags = ['daily']
) }}

with role_requirements as (

    select *
    from {{ ref('dim_country_role_requirements') }}
    where assignment_name = 'Country Owner'

),

assignments as (

    select *
    from {{ ref('dim_country_assignments') }}

),

final as (

    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['r.country_code', 'a.assigned_slack_user_id']) }} as country_assignment_id,

        -- IDs
        a.assigned_slack_user_id,

        -- Strings
        a.assigned_full_name,
        r.country_code,

        -- Numerics

        -- Booleans
        a.is_assigned_profile_active,

        -- Dates

        -- Timestamps
        a.country_assignment_created_at,

        -- Semi-structured data

        -- Other

    from role_requirements as r
        inner join assignments as a
            on r.country_code = a.country_code
            and r.assignment_id = a.assignment_id

    qualify row_number() over (partition by r.country_code, a.assigned_slack_user_id order by a.country_assignment_created_at desc) = 1

)

select *
from final
