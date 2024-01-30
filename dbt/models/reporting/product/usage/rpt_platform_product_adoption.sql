-- rpt_platform_product_adoption.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['daily']
) }}

with active_orgs as (
    select distinct
        date::date as month,
        organization_id
    from
        {{ ref('fact_organization_activity') }}
),

final as (
    select
        a_orgs.month,
        a_orgs.organization_id,
        coalesce(p_adop.num_background_checks, 0) as num_background_checks,
        coalesce(p_adop.total_background_checks, 0) as total_background_checks,
        coalesce(p_adop.num_registration_submissions, 0) as num_registration_submissions,
        coalesce(p_adop.total_registration_submissions, 0) as total_registration_submissions,
        coalesce(p_adop.num_sv_files, 0) as num_sv_files,
        coalesce(p_adop.total_sv_files, 0) as total_sv_files,
        coalesce(p_adop.num_custom_documents, 0) as num_custom_documents,
        coalesce(p_adop.total_custom_documents, 0) as total_custom_documents,
        coalesce(p_adop.num_termination_reasons, 0) as num_termination_reasons,
        coalesce(p_adop.total_termination_reasons, 0) as total_termination_reasons,
        coalesce(p_adop.num_termination_letters, 0) as num_termination_letters,
        coalesce(p_adop.total_termination_letters, 0) as total_termination_letters
    from
        active_orgs as a_orgs
        left join {{ ref('int_platform_product_adoption_metrics') }} as p_adop
            on
                a_orgs.month = p_adop.month
                and a_orgs.organization_id = p_adop.organization_id
)

select
    {{ dbt_utils.generate_surrogate_key(['month', 'organization_id']) }} as unique_key,
    *
from
    final
