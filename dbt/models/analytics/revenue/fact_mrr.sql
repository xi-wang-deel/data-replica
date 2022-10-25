{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'revenue',
    tags = ['hourly', 'revenue'],
    unique_key = 'mrr_key',
) }}

/****************** TODO ********************
Change to incremental
********************************************/

/********************************************
Monthly revenue. Revenue comes from Saas fess
for non-eor contracts.
For eor contracts we use base_eor

These are expected values for the current month (maybe last 2 months).
To get the actual value we need to check if 
there is a paid invoice for a given month and contract.
********************************************/

{%- if is_incremental() %}
    {%- set date_query -%}
        select 1 from {{ this }} where month = date_trunc(month, current_date) limit 1
    {% endset %}

    {%- if execute -%}
        {%- set date_result = run_query(date_query) -%}
        {%- set month_rollover = date_result.columns[0].values() == () -%}

        {{ log("MRR Monthly Rollover: " ~ month_rollover, True) }}
    {% endif %}
{%- endif %}


with recursive monthly_invoice as (
    select
        contract_id,
        date_trunc(month, paid_at::date) as paid_month,
        sum(amount_usd) as amount_usd,
        1 as cnt
    from {{ ref('fact_invoices') }}
    where 
        paid_month < date_trunc(month, current_date)
        and is_paid = true
    group by 1, 2

    -- Take the prev month as the current month to populate unpaid invoices
    union all
    select
        contract_id,
        date_trunc(month, current_date) as paid_month,
        amount_usd,
        cnt - 1 as cnt
    from monthly_invoice
    where
        paid_month = date_trunc(month, current_date) - interval '1 month'
        and cnt > 0
),

shield_mrr as (
    select
        scs.contract_id, -- real contracts (under msa agreement)
        i.paid_month,
        iff(sow.platform_fee_type = 'percentage', (sow.platform_fee / 100) * i.amount_usd, sow.platform_fee) as shield_fee
    from
        {{ active_snapshot('shield_sows_snapshot') }} sow -- This should use snapshots to check changes per month. At the moment of writing there were no snapshots
        join {{ active_snapshot('shield_msa_data_snapshot') }} smd
            on sow.shield_msa_datum_id = smd.shield_msa_datum_id
        join {{ active_snapshot('shield_agreement_snapshot') }} sas
            on sas.msa_contract_id = smd.contract_id
        join {{ active_snapshot('shielded_contracts_snapshot') }} scs
            on scs.shield_agreement_datum_id = sas.shield_agreement_id
        left join monthly_invoice i
            on scs.contract_id = i.contract_id
),

monthly_dates as (
    select distinct
        date_trunc(month, date) as month_date,
        month as month_number
    from {{ ref('dim_date') }}
    where date between '2019-01-01' and current_date
),

service_fee as (
    select
        date_trunc(month, created_at) as created_month,
        contract_id,
        sum(amount_usd) as service_fee
    from {{ ref('rev_service_fees') }}
    where is_deel_shield = false -- exclude service fees for shield not to duplicate with shield_mrr subquery
    group by
        1, 2
),

monthly_contract as (
    select
        date_trunc(month, a.date) as month_date,
        a.contract_id,
        a.team_id,
        a.client_profile_id,
        a.contractor_profile_id,
        a.organization_id,
        a.is_shielded,
        a.contract_type
    from {{ ref('fact_contract_history') }} a
    where 
        a.contract_type != 'employee'
        and a.is_active = true
        and date = (select max(date) from {{ ref('fact_contract_history') }} where contract_id = a.contract_id and date_trunc(month, date) = date_trunc(month, a.date))
    order by 1, 2
),

fees as (
    select
        ifnull(s.contract_id, c.contract_id) as _contract_id,
        s.team_id,
        ifnull(s.organization_id, c.organization_id) as organization_id,
        s.profile_id,
        iff(s.contract_id is null, s.type, s.type || '_from_contract') as fee_type,
        s.type as raw_fee_type,
        iff(s.type != 'free', s.amount, 0) as amount,
        s.reason_for_trial,
        s.trial_end_at,
        s.created_at,
        c.contract_type = 'eor' as is_eor,
        ifnull(s.deleted_at, iff(s._fivetran_deleted = true, s._fivetran_synced, null)) as _deleted_at,
        iff(s.dbt_valid_from = (select min(dbt_valid_from) from {{ ref('saasfees_snapshot') }} where saasfees_id = s.saasfees_id), s.created_at, s.dbt_valid_from) as valid_from,
        ifnull(_deleted_at, s.dbt_valid_to) as valid_to,
        null as valid_from_rollover
    from
        {{ ref('saasfees_snapshot') }} s
        left join {{ ref('fact_contracts') }} c
            on s.team_id = c.team_id
    {%- if is_incremental() %}
    where s.dbt_valid_from > (select max(valid_from) from {{ this }}) -- or contract changes
    {%- endif %}
    qualify row_number() over (partition by fee_type, _contract_id, s.team_id, date_trunc(month, valid_from) order by valid_from desc) = 1 -- taking the last record per month
    order by
        is_eor
),

rollover_fees as (
    select * 
    from fees

    {%- if is_incremental() and month_rollover %}
    union all
    select
        t.contract_id as _contract_id,
        t.team_id,
        t.organization_id,
        t.profile_id,
        fee_type,
        t.amount,
        t.reason_for_trial,
        t.trial_end_at,
        t.created_at,
        t.type = 'eor' as is_eor,
        null as _deleted_at,
        t.valid_from,
        t.valid_to,
        current_date as valid_from_rollover
    from {{ this }} t
    where 
        t.month = (select max(month) from {{ this }})
        and not exists (select 1 from fees where _contract_id = t.contract_id)
    {%- endif %}
),

-- EOR should not have SAAS fees.
-- This splits EOR records and ensures there is only one contract type for EOR
fees_eor as (
    select
        _contract_id,
        team_id,
        organization_id,
        profile_id,
        reason_for_trial,
        fee_type,
        amount,
        created_at,
        trial_end_at,
        valid_from,
        valid_to,
        valid_from_rollover
    from rollover_fees
    where 
        is_eor = false
        and raw_fee_type != 'per_equipment'

    union all
    select
        _contract_id,
        team_id,
        organization_id,
        profile_id,
        reason_for_trial,
        'eor' as fee_type,
        null as amount,
        min(created_at) as created_at,
        max(trial_end_at) as trial_end_at,
        min(valid_from) as valid_from,
        max(iff(valid_to is not null, valid_to, dateadd(month, 1, current_date))) as valid_to,
        max(valid_from_rollover) as valid_from_rollover
    from rollover_fees
    where is_eor = true
    group by
        _contract_id,
        team_id,
        organization_id,
        profile_id,
        reason_for_trial
    order by
        _contract_id,
        team_id,
        valid_from
)

select
    d.month_date as month,
    s.fee_type,
    c.contract_id,
    e.eor_contract_id,
    ifnull(s.team_id, c.team_id) as team_id,
    ifnull(c.organization_id, t.organization_id) as organization_id,
    c.client_profile_id,
    ifnull(e.employee_profile_id, c.contractor_profile_id) as contractor_profile_id,
    t.deel_fee_percent / 100 as team_fee_percent,
    i.amount_usd * team_fee_percent as team_service_fee,
    coalesce(iff(s.fee_type = 'eor', e.management_fee_usd, s.amount), 0) as pricing_amount,
    coalesce(f.service_fee, 0) as service_fee,
    coalesce(sh.shield_fee, 0) as shield_fee,
    round(ifnull(service_fee, 0) + ifnull(pricing_amount, 0) + ifnull(sh.shield_fee, 0) + ifnull(team_service_fee, 0), 2) as mrr,
    ifnull(c.is_shielded, t.is_deel_shield) as is_shielded,
    s.reason_for_trial,
    s.trial_end_at,
    case -- *********** What if more than one case? ***********
        when c.contract_type in ('eor', 'employee') then 'eor'
        when ifnull(c.is_shielded, t.is_deel_shield) = true then 'shield'
        when c.contract_type in ('payg_milestones') then 'milestone'
        when c.contract_type in ('ongoing_time_based') then 'fixed'
        when c.contract_type in ('pay_as_you_go_time_based', 'payg_tasks') then 'payg'
        when c.contract_type in ('global_payroll', 'gp_client_agreement') then 'gp'
        else 'other'
    end as pricing_group,
    case
        when s.amount = 49.00 and s.fee_type like 'per_contract%' then 'Standard'
        when s.amount = 25.00 and s.fee_type like 'per_contract%' then 'Startup Pricing'
        when s.amount = 35.00 and s.fee_type like 'per_contract%' and datediff(month, s.created_at, s.trial_end_at) = 12 then 'YC W21'
        when s.amount = 35.00 and s.fee_type like 'per_contract%' and datediff(month, s.created_at, s.trial_end_at) = 6 then 'YC Alumni'
        when s.fee_type like 'per_equipment%' then null
        else 'Custom'
    end as pricing_type,
    s.valid_from,
    {{ dbt_utils.surrogate_key(['d.month_date', 'c.contract_id', 'fee_type']) }} as mrr_key
from
    fees_eor s
    join monthly_dates d
        on d.month_date >= date_trunc(month, ifnull(s.valid_from_rollover, s.valid_from))
        and d.month_date < date_trunc(month, ifnull(s.valid_to, dateadd(month, 1, current_date)))
    join monthly_contract c
        on s._contract_id = c.contract_id
        and d.month_date = c.month_date
    left join {{ ref('dim_team') }} t
        on ifnull(s.team_id, c.team_id) = t.team_id
    left join {{ ref('base_eor_contracts') }} as e
        on e.contract_id = c.contract_id
        and c.contract_type = 'eor'
    left join service_fee f
        on c.contract_id = f.contract_id
        and d.month_date = f.created_month
    left join shield_mrr sh
        on s._contract_id = sh.contract_id
        and d.month_date = sh.paid_month
    left join monthly_invoice i
        on d.month_date = i.paid_month
        and s._contract_id = i.contract_id
where exists (select 1 from {{ ref('fact_invoices') }} where is_paid = true and type = 'PAYMENT' and contract_id = c.contract_id) -- This should also check if the invoice was paid no later than 2 months ago
order by
    c.contract_id,
    ifnull(s.team_id, c.team_id),
    d.month_date