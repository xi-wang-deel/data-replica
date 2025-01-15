-- fact_mobility_process_form_requirements_submissions.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'mobility',
    tags = ['hourly']
  )
}}

with form_requirements as (
    select
        req.form_requirement_id,
        req.country_requirement_process_id,
        req.form_id,
        fla.value::string as visa_type_id,
        req.created_at
    from {{ ref('stg_deel_mobility__form_requirements') }} as req,
        table(flatten(input => req.visa_types)) as fla
    where
        req.archived_at is null
        and
        req.deleted_at is null
),

all_form_requirements as (
    select
        crp.process_type_id,
        fr.visa_type_id,
        fr.form_id,
        fr.created_at
    from
        {{ ref('stg_deel_mobility__country_requirement_processes') }} as crp
        inner join form_requirements as fr
            on crp.country_requirement_process_id = fr.country_requirement_process_id
),

process_form_requirements as (
    select
        pr.process_id,
        fr.form_id,
        fr.created_at,
        true as is_required
    from
        {{ ref('stg_deel_mobility__cases') }} as ca
        inner join {{ ref('stg_deel_mobility__processes') }} as pr
            on ca.case_id = pr.case_id
        inner join all_form_requirements as fr
            on
                ca.visa_type_id = fr.visa_type_id
                and
                pr.process_type_id = fr.process_type_id
    group by
        1, 2, 3, 4
    qualify row_number() over (partition by pr.process_id, fr.form_id order by fr.created_at desc) = 1
),

process_form_additional_requirements as (
-- we only want to get the last requirement per form per process
    select
        afr.process_id,
        afr.form_id,
        afr.created_at,
        false as is_required
    from {{ ref('stg_deel_mobility__additional_form_requirements') }} as afr
        left join process_form_requirements as pfr
            on
                afr.process_id = pfr.process_id
                and
                afr.form_id = pfr.form_id
    where
        pfr.process_id is null
        and
        afr.deleted_at is null
    qualify row_number() over (partition by afr.process_id, afr.form_id order by afr.created_at desc) = 1
),

requirements_union as (
    select *
    from process_form_requirements

    union all

    select *
    from process_form_additional_requirements
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['ru.process_id', 'ru.form_id', 'pfs.form_submission_id']) }} as unique_key,
        ru.process_id,
        ru.form_id,
        ru.is_required,
        pfs.form_submission_id is not null as has_form_submission,
        coalesce(pfs.status, 'PENDING') as submission_status,
        pfs.form_submission_id,
        ru.created_at as required_at,
        pfs.created_at as submitted_at
    from
        requirements_union as ru
        left join {{ ref('stg_deel_mobility__process_form_submissions') }} as pfs
            on
                ru.process_id = pfs.process_id
                and
                ru.form_id = pfs.form_id
)

select *
from final
