-- fact_contracts_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['daily']
) }}

-- This should probably read from contract_snapshots instead of fact_contracts. Will look into re-write

with active_eor_payrolls as (
    select distinct
        d.date,
        p.eor_contract_id
    from {{ ref('eor_payrolls_snapshot') }} as p
        inner join {{ ref('dim_date') }} as d
            on d.date between p.start_at and p.ends_at
    where
        p.status in ('completed', 'locked', 'active')
        and p.deleted_at is null
        and p.eor_contract_id is not null
),

conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

invoices as (
    select
        contract_id,
        avg(amount) as average_invoice_amount
    from {{ ref('base_invoices') }}
    group by 1
),

contract_salaries as (
    select
        c.contract_id,
        case
            when coalesce(ws.rate, 0) = 0 then i.average_invoice_amount
            else ws.rate
        end as ws_rate,
        case
            when
                coalesce(ws.rate, 0) = 0
                or ws.scale = 'custom'
                or ws.scale is null then ws.cycle_scale
            else ws.scale
        end as ws_scale,
        case
            when ws_scale = 'hourly' then 2048  -- 8 hours in a day
            when ws_scale = 'daily' then 256
            when ws_scale = 'weekly' then 52
            when ws_scale = 'biweekly' then 26
            when ws_scale = 'semimonthly' then 24
            when ws_scale = 'monthly' then 12
            when ws_scale = 'annual' then 1
        end as month_scaling,
        coalesce(ec.salary, ws_rate * month_scaling) / fxcs.fx_rate as annual_salary_in_usd,
        case
            -- Remove > $2M (want trends) and payg skew
            when c.contract_type in ('payg_tasks', 'pay_as_you_go_time_based', 'payg_milestones') and annual_salary_in_usd >= 1000000 then null
            when annual_salary_in_usd >= 2000000 then null
            else annual_salary_in_usd
        end as annual_salary_usd
    from
        {{ ref('int_contracts') }} as c
        left join {{ ref('base_eor_contracts') }} as ec
            on c.contract_id = ec.contract_id
        left join {{ ref('stg_deel_public__work_statements') }} as ws
            on
                c.contract_id = ws.contract_id
                and ws.status = 'active'
        left join conversion as fxcs
            on
                c.currency = fxcs.to_currency
                and fxcs.conversion_date = c.created_at::date
        left join invoices as i
            on c.contract_id = i.contract_id
),

contract_addons as (
    select
        date,
        contract_id,
        product_id,
        product_type
    from {{ ref('int_contract_addon_daily') }}
    qualify row_number() over (partition by contract_id order by activated_at desc) = 1
),

active_contracts as (
    select
        aca.date,
        aca.is_month_last_day_or_now,
        case
            when aca.date = last_day(aca.date, 'quarter') and date_trunc('quarter', aca.date) != date_trunc('quarter', current_date()) then 1
            when aca.date = current_date() then 1
            else 0
        end as is_end_of_quarter_or_now,
        aca.contract_id,
        aca.client_profile_id,
        aca.contractor_profile_id,
        aca.is_effective,
        c.team_id,
        aca.is_shielded,
        aca.organization_id,
        'https://admin.deel.network/contracts/' || aca.contract_oid as admin_dash_link,
        c.contract_type,
        c.contract_type_main,
        c.contract_type_group,
        c.status as contract_status,
        c.completed_at as completed_date,
        c.country,
        c.state,
        c.currency,
        c.job_title_name,
        coalesce(ec.late_start_date, ec.start_date, c.effective_date) as start_date,
        cli.email as client_email,
        cli.name as client_name,
        cli.country as client_country,
        cli.last_organization_id as client_last_organization_id,
        con.email as contractor_email,
        con.name as contractor_name,
        con.country as contractor_country,
        org.name as company_name,
        lag(aca.date) over (partition by c.contract_id order by aca.date asc) as previous_date,
        lag(aca.date) over (partition by c.contract_id order by aca.date desc) as next_date,
        -- EOR Fields
        ec.employment_country,
        ec.employment_state,
        eor.eor_id,
        eor.eor_name,
        eor.eor_legal_name,
        eor.eor_type,
        eor.is_internal as eor_is_internal,
        case
            when ec.is_termination_in_progress = 1 and aca.date = current_date() then 'termination_in_progress'
            when ec.first_deposit_paid_at is null then 'awaiting_deposit'
            when ec.actual_start_date > current_date() then 'start_date_in_future'
            else 'live_employee'
        end as eor_active_type,
        et.type as eor_termination_type,
        iff(p.eor_contract_id is null, false, true) as is_payroll_active,
        iff(cpm.contract_id is not null, true, false) as is_contract_payable_current_month,
        -- PR fields
        coalesce(c.job_title_name, ec.job_title) as job_title,
        {{ generate_job_title_group('c.job_title_name', 'ec.job_title') }} as job_title_group,
        coalesce(
            iff(org.billing_country_code = 'Unknown', null, org.billing_country_code),
            iff(org.legal_entity_country_code = 'Unknown', null, org.legal_entity_country_code),
            cli.country
        ) as hiring_country,
        csal.annual_salary_usd,
        case
            when
                aca.date < '2023-10-01'
                and org.legal_entity_country_code not in ('US', 'CA')
                and aca.contract_type_main not in ('eor', 'ic')
                and c.country not in {{ list_bgc_eligible_countries() }}
                then false
            else true
        end as is_background_check_eligible,
        coalesce(bc.contract_id is not null, false) as has_background_check,
        iff(c.contract_type in ('employee', 'shield_msa'), true, false) as is_msa,
        iff(addons.contract_id is not null and addons.product_type = 'nda', true, false) as has_nda_active,
        iff(addons.contract_id is not null and addons.product_type = 'dpa', true, false) as has_dpa_active,
        iff(addons.contract_id is not null and addons.product_type = 'hofy', true, false) as has_hofy_active,
        iff(addons.contract_id is not null and addons.product_type = 'travel_insurance', true, false) as has_travel_insurance_active,
        iff(addons.contract_id is not null and addons.product_type = 'we_work', true, false) as has_wework_active,
        aca.activated_at,
        aca.deactivated_at
    from
        {{ ref('int_all_contracts_activity') }} as aca
        left join {{ ref('int_contracts') }} as c
            on aca.contract_oid = c.contract_oid
        left join {{ ref('dim_team') }} as ts
            on c.team_id = ts.team_id
        left join {{ ref('dim_organization') }} as org
            on ts.organization_id = org.organization_id
        left join {{ ref('stg_deel_public__profile') }} as cli
            on aca.client_profile_id = cli.profile_id
        left join {{ ref('stg_deel_public__profile') }} as con
            on aca.contractor_profile_id = con.profile_id
        -- EOR joins
        left join {{ ref('fact_eor_contracts') }} as ec
            on aca.contract_id = ec.contract_id
        left join {{ ref('dim_eors') }} as eor
            on ec.eor_id = eor.eor_id
        left join active_eor_payrolls as p
            on
                ec.eor_contract_id = p.eor_contract_id
                and aca.date = p.date
        left join contract_salaries as csal
            on aca.contract_id = csal.contract_id
        left join {{ ref('eor_termination_flows') }} as et
            on
                ec.eor_contract_id = et.eor_contract_id
                and et.status != 'CANCELLED'
        left join {{ ref('fact_background_checks') }} as bc
            on
                aca.contract_id = bc.contract_id
                and aca.date >= bc.created_at
                and c.status not in ('completed', 'user_cancelled', 'cancelled')
        left join {{ ref('int_contract_payable_monthly') }} as cpm
            on
                aca.contract_id = cpm.contract_id
                and date_trunc('month', aca.date) = cpm.issued_month
        left join contract_addons as addons
            on
                aca.contract_id = addons.contract_id
                and aca.date = addons.date
    where
        aca.contract_id > 0
)

select

    date,
    is_month_last_day_or_now,
    is_end_of_quarter_or_now,

    -- IDs
    contract_id,
    client_profile_id,
    contractor_profile_id,
    organization_id,
    team_id,
    client_last_organization_id,
    eor_id,

    -- Strings
    admin_dash_link,
    contract_type,
    contract_type_main,
    contract_type_group,
    contract_status,
    client_email,
    client_name,
    client_country,
    contractor_email,
    contractor_name,
    contractor_country,
    company_name,
    job_title,
    job_title_group,
    hiring_country,

    -- EOR Fields
    employment_country,
    employment_state,
    eor_name,
    eor_legal_name,
    eor_type,
    eor_active_type,
    eor_termination_type,
    country,
    state,
    currency,
    job_title_name,

    -- Booleans
    eor_is_internal,
    is_payroll_active,
    is_shielded,
    is_msa, -- will always be false as we are not recording msa contracts here anymore
    iff(to_char(date, 'YYYY-MM') < to_char(start_date + interval '1 months', 'YYYY-MM'), true, false) as is_new_contract,
    is_background_check_eligible,
    has_background_check,
    case
        when previous_date is null or previous_date < date - interval '1 day' then 'activated_contract'
        when next_date is null and date < current_date() then 'deactivated_contract'
    end as is_activated_or_deactivated,
    is_effective,
    is_contract_payable_current_month,
    has_nda_active,
    has_dpa_active,
    has_hofy_active,
    has_travel_insurance_active,
    has_wework_active,

    -- Numbers
    annual_salary_usd,

    -- Dates
    completed_date,
    start_date,
    previous_date,
    next_date,
    activated_at,
    deactivated_at

from active_contracts
