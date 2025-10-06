-- amazon_dsp_report_base.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'customer_analytics',
    tags = ['daily']
) }}

with dsp_orgs as (
    select
        seed.dsp_organization_uuid,
        o.name as company_name,
        seed.dsp_country
    from {{ ref('seed__amazon_dsp_reference') }} as seed
        inner join {{ ref('stg_deel_public__organizations') }} as o
            on seed.dsp_organization_uuid = o.organization_uuid
),

employment_type as (
    select
        c.contract_oid,
        et.type as employment_type
    from {{ ref('stg_deel_public_stream__contract') }} as c
        left join {{ ref('stg_deel_employments_stream__employments') }} as emp
            on c.contract_oid = emp.contract_oid
        left join {{ ref('stg_deel_employments_stream__employment_terms') }} as et
            on
                emp.employment_id = et.employment_id
                and et.status in ('ACTIVE', 'ENDED')
    qualify row_number() over (partition by c.contract_oid order by et.effective_date desc) = 1
),

final as (
    select
        dsp_orgs.dsp_country,
        dsp_orgs.company_name,
        w.deel_people_id,
        w.custom_fields['Business Unit Code']::text as business_unit_code,
        w.custom_fields['DSP Short Code']::text as dsp_short_code,
        w.custom_fields['Delivery Station']::text as delivery_station,
        w.contract_id,
        w.custom_fields['Transporter ID']::text as transporter_id,
        w.legal_last_name,
        w.legal_first_name,
        w.job_title,
        w.city,
        w.start_date,
        round((current_date() - w.start_date) / 365.25, 2) as years_of_service,
        w.worker_status as position_status,
        w.date_of_birth,
        round((current_date() - w.date_of_birth) / 365.25, 0) as employee_age,
        null as national_id, -- we don't have this data
        null as national_id_expiration_date, -- we don't have this data
        null as license_certification_id, -- we don't have this data
        null as license_certification_expiration_date, -- we don't have this data
        w.compensation_rate,
        w.compensation_scale,
        tts.work_hours_per_week as work_schedule_hours,
        et.employment_type,
        c.data['additionalInfo']['paidBasis']::text as au_basis_of_work,
        wc.termination_end_date::date as termination_end_date,
        wt.termination_reason,
        wc.first_work_date::date as first_work_date,
        wc.actual_end_date::date as actual_end_date

    from {{ source('ddd_people', 'dim_workers_source') }} as w
        inner join dsp_orgs
            on w.organization_id = dsp_orgs.dsp_organization_uuid
        left join {{ source('ddd_people', 'dim_worker_contracts_source') }} as wc
            on w.contract_id = wc.contract_id
        left join {{ source('ddd_people', 'dim_worker_terminations_source') }} as wt
            on wc.contract_id = wt.contract_id
        left join {{ ref('stg_deel_public_stream__contract') }} as c
            on w.contract_id = c.contract_oid
        left join {{ source('ddd_time_tracking', 'dim_time_tracking_schedules_source') }} as tts
            on wc.contract_id = tts.contract_id
        left join employment_type as et
            on wc.contract_id = et.contract_oid
)

select *
from final
