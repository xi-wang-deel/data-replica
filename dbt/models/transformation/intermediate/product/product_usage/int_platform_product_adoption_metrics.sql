-- int_platform_product_adoption_metrics.sql

{{ config(
    materialized = 'table',
    schema = 'onboarding',
    unique_key = ['profile_id'],
    tags = ['hourly', 'product']
) }}

with orgs_and_dates as (
    select distinct
        organ.organization_id,
        date_trunc('month', dates.date) as month
    from
        {{ ref('base_organization') }} as organ
        cross join {{ ref('dim_date') }} as dates
    where
        dates.date <= current_date
),

background_checks_adoption as (
    select
        date_trunc('month', created_at::date) as month,
        organization_id,
        count(distinct background_check_id) as num_background_checks,
        sum(num_background_checks) over (partition by organization_id order by month asc) as total_background_checks
    from
        {{ ref('stg_deel_public__background_checks') }}
    group by
        1, 2
),

custom_documents_adoption as (
    select
        date_trunc('month', created_at::date) as month,
        organization_id,
        count(distinct worker_document_requirement_id) as num_custom_documents,
        sum(num_custom_documents) over (partition by organization_id order by month asc) as total_custom_documents
    from
        {{ ref('int_worker_document_requirements_templates') }}
    group by
        1, 2
),

svf_adoption as (
    select
        date_trunc('month', p_files.created_at::date) as month,
        sv_files.organization_id,
        count(distinct p_files.file_id) as num_sv_files,
        sum(num_sv_files) over (partition by sv_files.organization_id order by month asc) as total_sv_files
    from
        {{ ref('stg_deel_public__files') }} as p_files
        inner join {{ ref('stg_deel_public__organization_secure_vault_files') }} as sv_files
            on p_files.file_id = sv_files.file_id
    group by
        1, 2
),

registration_adoption as (
    select
        date_trunc('month', ledsb.created_at::date) as month,
        entities.organization_id,
        count(distinct ledsb.legal_entity_document_submissions_id) as num_registration_submissions,
        sum(num_registration_submissions) over (partition by entities.organization_id order by month asc) as total_registration_submissions
    from {{ ref('stg_deel_public__legal_entities') }} as entities
        inner join {{ ref('stg_deel_public__legal_entity_document_submissions') }} as ledsb
            on entities.legal_entity_id = ledsb.legal_entity_id
    group by
        1, 2
),

termination_reasons_adoption as (
    select
        date_trunc('month', created_at::date) as month,
        organization_id,
        count(distinct custom_termination_reason_id) as num_termination_reasons,
        sum(num_termination_reasons) over (partition by organization_id order by month asc) as total_termination_reasons
    from
        {{ ref('stg_deel_public__custom_termination_reasons') }}
    group by
        1, 2
),

final as (
    select
        org_date.month,
        org_date.organization_id,
        coalesce(bgc_ad.num_background_checks, 0) as num_background_checks,
        coalesce(bgc_ad.total_background_checks, 0) as total_background_checks,
        coalesce(reg_ad.num_registration_submissions, 0) as num_registration_submissions,
        coalesce(reg_ad.total_registration_submissions, 0) as total_registration_submissions,
        coalesce(svf_ad.num_sv_files, 0) as num_sv_files,
        coalesce(svf_ad.total_sv_files, 0) as total_sv_files,
        coalesce(cud_ad.num_custom_documents, 0) as num_custom_documents,
        coalesce(cud_ad.total_custom_documents, 0) as total_custom_documents,
        coalesce(ter_ad.num_termination_reasons, 0) as num_termination_reasons,
        coalesce(ter_ad.total_termination_reasons, 0) as total_termination_reasons
    from
        orgs_and_dates as org_date
        left join background_checks_adoption as bgc_ad
            on
                org_date.month = bgc_ad.month
                and org_date.organization_id = bgc_ad.organization_id
        left join registration_adoption as reg_ad
            on
                org_date.month = reg_ad.month
                and org_date.organization_id = reg_ad.organization_id
        left join svf_adoption as svf_ad
            on
                org_date.month = svf_ad.month
                and org_date.organization_id = svf_ad.organization_id
        left join custom_documents_adoption as cud_ad
            on
                org_date.month = cud_ad.month
                and org_date.organization_id = cud_ad.organization_id
        left join termination_reasons_adoption as ter_ad
            on
                org_date.month = ter_ad.month
                and org_date.organization_id = ter_ad.organization_id
)

select
    {{ dbt_utils.generate_surrogate_key(['month', 'organization_id']) }} as unique_key,
    *
from
    final
