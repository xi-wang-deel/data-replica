{{ config(
    materialized = 'incremental',
    schema = 'deel',
    tags = ['hourly'],
    unique_key = 'contract_key',
) }}

/********************************************
Contracts at a daily level.
Each contract shows the last activity for each day.
Onece a contract is done it does not show up in future days.

********************************************/

{%- if is_incremental() %}
    {%- set date_query -%}
        select 1 from {{ this }} where date = current_date limit 1
    {% endset %}

    {%- if execute -%}
        {%- set date_result = run_query(date_query) -%}
        {%- set daily_rollover = date_result.columns[0].values() == () -%}

        {{ log("Contract Daily Rollover: " ~ daily_rollover, True) }}
    {% endif %}
{%- endif %}


with base_contracts as (
    select
        *,
        iff(c.dbt_valid_from = (select min(dbt_valid_from) from {{ ref('contract_snapshot') }} where contract_id = c.contract_id), c.created_at, c.dbt_valid_from) as valid_from,
        ifnull(c.deleted_at, iff(c._fivetran_deleted = true, c._fivetran_synced, null)) as _deleted_at,
        iff(c.created_at > c.completed_at, c.created_at, c.completed_at) as __completed_at, -- some records have a compleation date older than the record creation. This allows them to flow in
        dateadd(d, 1, ifnull(iff(c.status in ('completed', 'cancelled', 'user_cancelled'), c.dbt_valid_from, null), __completed_at)) as _completed_at -- Account for finished contracts with no compleation date. Add a day for the dim_date join
    from {{ ref('contract_snapshot') }} c
    {%- if is_incremental() %}
    where 
        c.dbt_valid_from > (select max(valid_from) from {{ this }})
        {%- if daily_rollover %}
        or c.dbt_valid_to is null
        {%- endif -%}

    {%- endif %}
    qualify row_number() over (partition by c.contract_id, valid_from::date order by valid_from desc) = 1
),

-- A finished contract might have multiple records (dbt/fivetran issue). This removes those.
-- Also checks for soft deleted records which deleted date got removed
single_ending as (
    select 
        *,
        ifnull(lag(_completed_at) over (partition by contract_id order by valid_from) != _completed_at, false) as _completed_lag,
        row_number() over (partition by contract_id, status, _completed_at is null, _deleted_at is null order by valid_from) as rn_extra_close
    from base_contracts
    qualify (_completed_lag = true and rn_extra_close > 1 and _completed_at is not null) = false
),

contracts as (
    select
        *,
        row_number() over (partition by contract_id order by valid_from desc) = 1 as last_record,
        coalesce(_deleted_at, iff(last_record = true, _completed_at, null), dbt_valid_to) as valid_to
    from single_ending
),

-- Not sure if this should be here.. but maybe
payroll as (
    /*select
        *,
        iff(dbt_valid_from = (select min(dbt_valid_from) from transformation.deel_public.eor_payrolls_snapshot where payroll_id = payroll_id), start_at, dbt_valid_from) as valid_from,
        ifnull(deleted_at, iff(_fivetran_deleted = true, _fivetran_synced, null)) as _deleted_at,
        {{ dbt_least(['ends_at', '_deleted_at', 'dbt_valid_to']) }} as valid_to
    from transformation.deel_public.eor_payrolls_snapshot
    qualify row_number() over (partition by payroll_id, valid_from::date order by valid_from desc) = 1
    */

    select
        eor_contract_id,
        min(start_at) as valid_from,
        max(ends_at) as valid_to
    from {{ active_snapshot('eor_payrolls_snapshot') }}
    where
        status in ('completed', 'locked', 'active')
        and deleted_at is null
        and eor_contract_id is not null
    group by 1
) 

select
    d.date,
    c.contract_id,
    c.contract_oid,
    c.client_profile_id,
    c.contractor_profile_id,
    c.creator_profile_id,
    c.team_id,
    t.organization_id,
    c.eor_team_id,
    sf.owner_id as sf_owner_id,
    c.template_id,
    c.seniority_id,
    c.client_legal_entity_id,

    iff(sc.contract_id is not null, true, t.is_deel_shield) as is_shielded,

    -- c.contract_id > 0
    greatest(c.client_signed_at, c.contractor_signed_at)::date <= d.date
        and ((c.status in ('in_progress', 'processing_payment', 'waiting_for_client_payment') and c.completed_at is null)
            or (c.status in ('completed', 'cancelled', 'user_cancelled') and c.completed_at::date > d.date)
    ) as is_active,
    lag(is_active) over (partition by c.contract_id order by d.date) != is_active and is_active = false 
        and ifnull(c._completed_at, '2000-01-01')::date != d.date as is_back_inactive,
    
    c._completed_at is not null as is_close,
    coalesce(ec.late_start_date, ec.start_date, c.effective_date) as actual_start_date,
    date_trunc(month, d.date) <= date_trunc(month, actual_start_date) as is_new_contract,

    d.date = last_day(d.date) as is_month_end,
    d.date = last_day(d.date, 'quarter') as is_quarter_end,
    decode( -- noqa: disable=L039
        c.timezone,
        null,                   'UTC',
        'Europe/Saratov',       'Etc/GMT-4',
        'Africa/Casablanca',    'Etc/GMT-1',
        'Asia/Atyrau',          'Etc/GMT-5',
        'Asia/Qostanay',        'Etc/GMT-6',
        'Asia/Yangon',          'Asia/Rangoon',
        'Asia/Famagusta',       'Asia/Nicosia',
        'America/Nuuk',         'America/Godthab',
        'America/Punta_Arenas', 'America/Santiago',
        c.timezone
    ) as timezone, 
    decode( 
        c.contract_type,
        'payg_milestones',          'milestone',
        'ongoing_time_based',       'fixed',
        'pay_as_you_go_time_based', 'payg',
        'payg_tasks',               'payg',
        'eor',                      'eor',
        'employee',                 'eor',
        'other'
    ) as contract_type_group, 
    -- noqa: enable=L039   

    s.seniority_level,
    s.seniority_name,
    
    c.name,
    nullif(c.state, '') as state,
    c.job_title_name,
    c.contract_type,
    c.completed_at,
    c.completion_date,
    c.effective_date,
    c.client_signed_at,
    c.contractor_signed_at,
    datediff(d, c.created_at, greatest(c.client_signed_at, c.contractor_signed_at)) as time_to_countersign,

    c.first_sign,
    c.status,
    c.currency,
    c.country,

    c.termination_notice_date,
    c.termination_notice_days,
    c.withholding_tax_percentage,
    c.invited_client_email,
    c.note,
    c.who_reports,
    c.approves,
    c.invited_contractor_email,
    c.may_have_equity,
    c.description,
    c.special_clause,
    c.client_signature,
    c.pdf,
    c.attachment,
    c.additional_information_reviewed_at,
    c.signed_completion_date,
    c.contractor_signature,
    c.is_main_income,
    c.country_specific_check_items_done,
    c.data,
    c.created_at,
    c._deleted_at as deleted_at,
    c.valid_from,
    c.valid_to,
    {{ dbt_utils.surrogate_key(['c.contract_id', 'd.date']) }} as contract_key
from
    contracts c
    join {{ ref('dim_date') }} d
        on d.date >= c.valid_from::date
        and d.date < ifnull(c.valid_to::date, dateadd(d, 1, current_date))
    left join {{ ref('dim_team') }} t
        on c.team_id = t.team_id
    left join {{ ref('dim_profile') }} cli
        on c.client_profile_id = cli.profile_id
    left join {{ ref('dim_profile') }} con
        on c.contractor_profile_id = con.profile_id
    left join {{ active_snapshot('seniority_snapshot') }} s
        on c.seniority_id = s.seniority_id

    left join {{ active_snapshot('shielded_contracts_snapshot') }} sc  -- Should this show changes? In case of a contract moving from non-shileded to shielded
        on sc.contract_id = c.contract_id

    -- for a more accurate representation we should have eor contract changes
    left join {{ ref('base_eor_contracts') }} ec
        on c.contract_id = ec.contract_id
    left join {{ active_snapshot('profile_snapshot') }} eor
        on ec.eor_profile_id = eor.profile_id

    left join {{ ref('sf_account_owner_history') }} as sf
        on t.organization_id = sf.organization_id
        and iff(c.contract_type = 'eor', ifnull(ec.first_deposit_paid_at::date, c.effective_date::date), c.effective_date::date) = sf.date

    left join payroll pr
        on ec.eor_contract_id = pr.eor_contract_id
        and d.date between pr.valid_from and pr.valid_to
where
    d.date <= current_date
order by
    d.date,
    c.contract_id





