-- fact_worker_adjustments_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_adjustments',
    tags = ['ddd', 'ddd_source'],
    enabled = False
    )
}}

with adjustment_reviews as (

    -- Select the most recent review for each adjustment, in case of multiple reviews per adjustment
    select *
    from {{ ref('stg_deel_adjustments__reviews') }}
    qualify row_number() over (partition by adjustment_id order by created_at desc) = 1

),

eor_hourly_reports as (

    -- Select hourly reports that show that adjustments have been paid. Else get the most recent one per adjustment
    select *
    from {{ ref('stg_deel_public__hourly_report') }}
    qualify row_number() over (partition by adjustment_service_id order by status = 'paid' desc, created_at desc) = 1

),

payroll_event_adjustments as (

    -- Select the most recent payroll event per adjustment, in case of multiple
    select
        pea.adjustment_id,
        pe.payroll_event_id,
        pe.cycle_start_date,
        pe.cycle_end_date
    from {{ ref('stg_deel_adjustments__payroll_event_adjustments') }} as pea
        left join {{ ref('stg_deel_employment__payroll_events') }} as pe
            on pea.payroll_event_id = pe.payroll_event_id
    qualify row_number() over (partition by pea.adjustment_id order by pe.payroll_event_id is not null desc, pe.created_at desc) = 1

),

category_contract_types as (

    select *
    from {{ ref('stg_deel_adjustments__category_contract_types') }}
    qualify row_number() over (partition by adjustment_category_id, contract_type order by payroll_report_column_system_name nulls last) = 1

),

profile_id_mapping as (

    -- A simple select distinct should already be de-duplicated, but the qualify is here for safety
    select
        contractor_profile_id as profile_id,
        deel_people_id
    from {{ source('int_ddd_people', 'ddd_int_worker_contracts') }}
    qualify row_number() over (partition by profile_id order by is_contract_active desc, created_at desc) = 1

),

result_eor as (
    select
        ar.adjustments_id::string as adjustment_id,
        c.organization_uuid as organization_id,
        ar.contract_oid as contract_id,
        c.legal_entity_id,
        c.group_id,
        apw.deel_people_id as submitted_by_deel_people_id,
        rpw.deel_people_id as reviewed_by_deel_people_id,
        ar.created_at,
        le.name as payroll_entity_name,
        c.contract_type,
        w.preferred_full_name as worker_name,
        ar.adjustment_title,
        ar.description,
        prc.label as adjustment_type,
        ac.adjustment_category_label as category,
        acg.category_group_label as category_group,
        c.compensation_currency as currency,
        ar.contract_currency_amount::varchar as amount,
        ar.is_recurring,
        hr.status = 'paid' as invoice_paid,
        lower(ar.adjustment_status) as status,
        case
            when pe.payroll_event_id is not null
                then to_char(pe.cycle_start_date, 'DD/MM/YYYY') || ' - ' || to_char(pe.cycle_end_date, 'DD/MM/YYYY')
            when ope.payroll_event_id is not null
                then to_char(ope.cycle_start_date, 'DD/MM/YYYY') || ' - ' || to_char(ope.cycle_end_date, 'DD/MM/YYYY')
            else '-'
        end as adjustment_cycle,
        ap.name as submitted_by,
        rp.name as reviewed_by,
        c.approvers_required,
        c.group_name as team,
        c.contract_country_code,
        ar.vendor_name as vendor
    from {{ ref('stg_deel_adjustments__adjustments') }} as ar
        inner join {{ source('int_ddd_people','ddd_int_worker_contracts') }} as c
            on ar.contract_oid = c.contract_oid
        inner join {{ source('int_ddd_people', 'ddd_int_workers') }} as w
            on c.hris_profile_id = w.hris_profile_id
        inner join {{ ref('stg_deel_public__eor_contracts') }} as ec
            on c.contract_id = ec.contract_id
        inner join {{ ref('stg_deel_public_eor__eors') }} as e
            on ec.eor_id = e.eor_id
        inner join {{ ref('stg_deel_public__legal_entities') }} as le
            on e.legal_entity_id = le.legal_entity_id
        inner join {{ ref('stg_deel_employment__payroll_settings') }} as ps
            on
                le.legal_entity_id = ps.payroll_legal_entity_id
                and ps.is_payroll_entity_setting_active = true
                and ps.is_latest_payroll_setting = true

        -- Get reporter profile
        inner join {{ ref('stg_deel_public__profile') }} as ap
            on ar.adjuster_profile_id = ap.profile_id
        left join profile_id_mapping as apw
            on ar.adjuster_profile_id = apw.profile_id

        -- Get reviewer profile
        left join adjustment_reviews as adjrev
            on ar.adjustments_id = adjrev.adjustment_id
        left join {{ ref('stg_deel_public__profile') }} as rp
            on adjrev.reviewer_profile_id = rp.profile_id
        left join profile_id_mapping as rpw
            on adjrev.reviewer_profile_id = rpw.profile_id
        left join {{ ref('stg_deel_employment__payroll_events') }} as ope
            on
                ps.payroll_settings_id = ope.payroll_settings_id
                and ope.state = 'OPEN'
                and ope.payroll_event_type = 'REGULAR'
        left join {{ ref('stg_deel_adjustments__categories') }} as ac
            on ar.adjustment_category_id = ac.category_id
        left join category_contract_types as acct
            on
                ac.category_id = acct.adjustment_category_id
                and c.contract_type::text = acct.contract_type::text
        left join {{ ref('stg_deel_employment__payroll_report_columns') }} as prc
            on
                prc.system_name = acct.payroll_report_column_system_name::text
                and prc.system_name in ('ALLOWANCE', 'BONUS', 'SALARY_ADVANCE', 'EXPENSE')
        left join {{ ref('stg_deel_adjustments__category_groups') }} as acg
            on ac.adjustment_category_group_id = acg.category_group_id
        left join eor_hourly_reports as hr
            on ar.adjustments_id = hr.adjustment_service_id
        left join payroll_event_adjustments as pe
            on ar.adjustments_id = pe.adjustment_id

    where
        ar.adjustment_status not in ('DECLINED', 'DRAFT')
),

result_ic as (
    select
        hr.hourly_report_uuid::string as adjustment_id,
        coalesce(c.organization_uuid, org.organization_uuid) as organization_id,
        c.contract_oid as contract_id,
        c.legal_entity_id,
        c.group_id,
        reporter_hp.deel_people_id as submitted_by_deel_people_id,
        reviewer_hp.deel_people_id as reviewed_by_deel_people_id,
        hr.created_at,
        le.name as payroll_entity_name,
        coalesce({{ generate_contract_type_group('c.contract_type') }}, c.contract_type, c_raw.contract_type) as contract_type,
        contractor.name as worker_name,
        hr.title as adjustment_title,
        hr.description,
        hr.type as adjustment_type,
        '' as category,
        '' as category_group,
        c.compensation_currency as currency,
        hr.total as amount,
        case
            when hr.recurring_report_id is null
                then 'No'
            else 'Yes'
        end as is_recurring,
        hr.status = 'paid' as invoice_paid,
        case
            when hr.status in ('approved', 'paid', 'processing')
                then 'approved'
            else hr.status
        end as status,
        case
            when pc.payment_cycle_id is not null
                then to_char(pc.start_at, 'DD/MM/YYYY') || ' - ' || to_char(pc.end_at, 'DD/MM/YYYY')
            else '-'
        end as adjustment_cycle,
        reporterprofile.name as submitted_by,
        reviewerprofile.name as reviewed_by,
        c.approvers_required,
        c.group_name as team,
        c.contract_country_code,
        '' as vendor
    from {{ ref('stg_deel_public__hourly_report') }} as hr
        left join {{ source('int_ddd_people', 'ddd_int_worker_contracts') }} as c
            on coalesce(hr.shield_source_contract_id, hr.contract_id) = c.contract_id
        left join {{ source('int_ddd_people', 'ddd_int_workers') }} as w
            on c.hris_profile_id = w.hris_profile_id
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on c.legal_entity_id = le.public_id

        -- Get reviewer profile
        left join {{ ref('stg_deel_public__profile') }} as reviewerprofile
            on hr.reviewer_profile_id = reviewerprofile.profile_id
        left join profile_id_mapping as reviewer_hp
            on hr.reviewer_profile_id = reviewer_hp.profile_id

        -- Get reporter profile
        left join {{ ref('stg_deel_public__profile') }} as reporterprofile
            on hr.reporter_profile_id = reporterprofile.profile_id
        left join profile_id_mapping as reporter_hp
            on hr.reporter_profile_id = reporter_hp.profile_id

        left join {{ ref('stg_deel_public__payment_cycle') }} as pc
            on hr.payment_cycle_id = pc.payment_cycle_id

        -- Joins to account for Shield MSA contracts (not included in ddd_int_worker_contracts)
        left join {{ ref('stg_deel_public__contract') }} as c_raw
            on hr.contract_id = c_raw.contract_id
        left join {{ ref('stg_deel_public__profile') }} as contractor
            on c_raw.contractor_profile_id = contractor.profile_id
        left join {{ ref('stg_deel_public__teams') }} as teams
            on c_raw.team_id = teams.team_id
        left join {{ ref('stg_deel_public__organizations') }} as org
            on teams.organization_id = org.organization_id

    where
        hr.type = 'expense'
        and hr.status not in ('declined', 'new', 'not_payable')
        and coalesce(c.contract_type, c_raw.contract_type) != 'eor'
),

final as (

    select * from result_eor
    union all
    select * from result_ic

)

select *
from final
