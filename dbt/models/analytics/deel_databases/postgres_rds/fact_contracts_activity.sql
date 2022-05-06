{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["hourly", "transform"]
) }}

with active_eor_payrolls as (
    select distinct
        d.date,
        p.eor_contract_id
    from {{ ref('eor_payrolls_snapshot') }} as p
    join {{ ref('dim_date') }} as d 
        on d.date between p.start_at and p.ends_at
    where
        p.status in ('completed', 'locked', 'active')
        and p.deleted_at is null
        and p.eor_contract_id is not null
),

active_contracts as (
    select 
        d.date,
        case
            when d.date = last_day(d.date) and date_trunc('month', d.date) != date_trunc('month', current_date()) then 1
            when d.date = current_date() then 1
            else 0
        end as is_month_last_day_or_now,
        case
            when d.date = last_day(d.date, 'quarter') and date_trunc('quarter', d.date) != date_trunc('quarter', current_date()) then 1
            when d.date = current_date() then 1
            else 0
        end as is_end_of_quarter_or_now,
        c.contract_id,
        'https://admin.deel.network/contracts/' || c.contract_oid as admin_dash_link,
        c.contract_type,
        c.status as contract_status,
        c.completed_at as completed_date,
        coalesce(ec.late_start_date,ec.start_date, c.effective_date ) as start_date,
        cli.email as client_email,
        cli.name as client_name,
        cli.country as client_country,
        cli.last_organization_id as client_last_organization_id,
        con.email as contractor_email,
        con.name as contractor_name,
        con.country as contractor_country,
        org.name as company_name,
        lag(d.date) over(partition by c.contract_id order by d.date asc) as previous_date,
        lag(d.date) over(partition by c.contract_id order by d.date desc) as next_date,
        -- EOR Fields
        ec.employment_country,
        ec.employment_state,
        eor.name as eor_name,
        eor.company_data['legalCompanyName']::varchar as eor_legal_name,
        case
            when ec.eor_is_affiliate = 'true' then 'affiliate'
            when ec.eor_is_deel = 'true' then 'deel'
            else 'partner'
        end as eor_type,
        case
            when ec.is_termination_in_progress = 1 and d.date = current_date() then 'termination_in_progress'
            when ec.first_deposit_paid_at is null then 'awaiting_deposit'
            when ec.start_date > current_date() then 'start_date_in_future'
            else 'live_employee'
        end as eor_active_type,
        iff(p.eor_contract_id is null, false, true) as is_payroll_active
    from 
        {{ ref('dim_date') }} d
        left join {{ active_snapshot('contract_snapshot') }} c
            on greatest(c.client_signed_at, c.contractor_signed_at) <= d.date  -- 'in_progress' from here onwards
            and (c.client_signed_at is not null and c.contractor_signed_at is not null)  -- contract started
            and c.contract_id > 0
            and (
                (c.status in ('in_progress', 'processing_payment', 'waiting_for_client_payment')  -- finished or still 'in_progress'
                    and c.completed_at is null)  
                or (c.status in ('completed', 'cancelled', 'user_cancelled')
                    and c.completed_at >= d.date)
                )
        left join {{ ref('dim_team') }} as ts
            on ts.team_id = c.team_id
        left join {{ ref('dim_organization') }} as org
            on ts.organization_id = org.organization_id
        left join {{ active_snapshot('profile_snapshot') }} cli
            on c.client_profile_id = cli.profile_id
        left join {{ active_snapshot('profile_snapshot') }} con
            on c.contractor_profile_id = con.profile_id
        -- EOR joins
        left join {{ ref('base_eor_contracts') }} ec
            on ec.contract_id = c.contract_id
        left join {{ active_snapshot('profile_snapshot') }} eor
            on ec.eor_profile_id = eor.profile_id
        left join active_eor_payrolls p
            on p.eor_contract_id = ec.eor_contract_id
            and p.date = d.date
    where 
        d.date <= current_date()
        and c.contract_id > 0
)

select
    ca.date,
    ca.is_month_last_day_or_now,
    ca.is_end_of_quarter_or_now,
    ca.contract_id,
    ca.admin_dash_link,
    ca.contract_type,
    ca.contract_status,
    ca.completed_date,
    ca.start_date,
    iff(to_char(ca.date, 'YYYY-MM') < to_char(ca.start_date + interval '1 months', 'YYYY-MM'), true, false) as is_new_contract,
    ca.client_email,
    ca.client_name,
    ca.client_country,
    ca.client_last_organization_id,
    ca.contractor_email,
    ca.contractor_name,
    ca.contractor_country,
    ca.company_name,
    ca.previous_date,
    ca.next_date,
    -- EOR Fields
    ca.employment_country,
    ca.employment_state,
    ca.eor_name,
    ca.eor_legal_name,
    ca.eor_type,
    ca.eor_active_type,
    ca.is_payroll_active,
    case when ca.previous_date is null or ca.previous_date < date - interval '1 day' then 'activated_contract'
         when ca.next_date is null and ca.date < current_date() then 'deactivated_contract'
    end as is_activated_or_deactivated
from active_contracts ca
