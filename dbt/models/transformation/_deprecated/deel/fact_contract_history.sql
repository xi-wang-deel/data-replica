{{ config(
    materialized = 'incremental',
    schema = 'deel',
    tags = ['hourly'],
    unique_key = 'contract_key',
    enabled = false
) }}


-- -- -- -- --
-- This model is deprecated and disabled, we store the data - however we are no longer updating records in our hourly job
-- -- -- -- --


/********************************************
Contracts at a daily level.
Each contract shows the last activity for each day.
Onece a contract is done it does not show up in future days.

TODO:
There are different ways to check if a contract is active, depending on the contract type.
Check the activity tables for them.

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
        c.dbt_valid_from as valid_from,
        ifnull(c.deleted_at, iff(c._fivetran_deleted = true, c._fivetran_synced, null)) as _deleted_at,
        iff(c.created_at > c.completed_at, c.created_at, c.completed_at) as __completed_at, -- some records have a compleation date older than the record creation. This allows them to flow in
        dateadd(d, 1, ifnull(iff(c.status in ('completed', 'cancelled', 'user_cancelled'), c.dbt_valid_from, null), __completed_at)) as _completed_at -- Account for finished contracts with no compleation date. Add a day for the dim_date join
    from {{ ref('contract_snapshot') }} c
    where true
    {%- if is_incremental() %}
        and c.dbt_valid_from > (select max(valid_from) from {{ this }})
        {%- if daily_rollover %}
        or c.dbt_valid_to is null
        {%- endif -%}
    {%- endif %}
        and {{ filter_out_test_profile_id('contractor_profile_id') }} -- TODO: this should be only in one place before/after snapshot
        and {{ filter_out_test_profile_id('client_profile_id') }} -- TODO: this should be only in one place before/after snapshot
        and {{ filter_out_test_contract_id('contract_id') }} -- TODO: this should be only in one place before/after snapshot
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
        coalesce(_deleted_at, iff(last_record = true, _completed_at, null), dbt_valid_to) as _valid_to,
        iff(_valid_to::date <= valid_from::date, valid_from + interval '1 day', _valid_to) as valid_to
    from single_ending
)


select
    d.date,
    c.contract_id,
    c.contract_oid,
    c.client_profile_id,
    c.contractor_profile_id,
    c.creator_profile_id,
    c.team_id,
    t.organization_id as t_organization_id,
    ifnull(t.organization_id, po.organization_id) as organization_id,
    c.eor_team_id,
    sf.owner_id as sf_owner_id,
    c.template_id,
    c.seniority_id,
    c.client_legal_entity_id,
    iff(sc.contract_id is not null, true, t.is_deel_shield) as is_shielded,

    -- is active
    iff(c.contract_type = 'shield_msa', c.created_at, ifnull(greatest(c.client_signed_at, c.contractor_signed_at), d.date + interval '1 day'))::date <= d.date
        and ((c.status in ('in_progress', 'processing_payment', 'waiting_for_client_payment') and c.completed_at is null)
            or (c.status in ('completed', 'cancelled', 'user_cancelled') and c.completed_at::date > d.date)
    ) as is_active,
    lag(is_active) over (partition by c.contract_id order by d.date) != is_active and is_active = false
        and ifnull(c._completed_at, '2000-01-01')::date != d.date as is_back_inactive,

    c.contract_type = 'eor' and c.effective_date <= d.date as generates_eor_revenue,

    ifnull(c._completed_at::date - interval '1 day', d.date + interval '1 day') <= d.date or c._deleted_at is not null as is_close,
    c._completed_at as closed_at,
    coalesce(ec.late_start_date, ec.start_date, c.effective_date) as actual_start_date,
    date_trunc(month, d.date) <= date_trunc(month, actual_start_date) as is_new_contract,

    d.date = last_day(d.date) as is_month_end,
    d.date = last_day(d.date, 'quarter') as is_quarter_end,
    decode( -- noqa: disable=L039
        c.timezone,
        null, 'UTC',
        'Europe/Saratov', 'Etc/GMT-4',
        'Africa/Casablanca', 'Etc/GMT-1',
        'Asia/Atyrau', 'Etc/GMT-5',
        'Asia/Qostanay', 'Etc/GMT-6',
        'Asia/Yangon', 'Asia/Rangoon',
        'Asia/Famagusta', 'Asia/Nicosia',
        'America/Nuuk', 'America/Godthab',
        'America/Punta_Arenas', 'America/Santiago',
        c.timezone
    ) as timezone,
    decode(
        c.contract_type,
        'payg_milestones', 'milestone',
        'ongoing_time_based', 'fixed',
        'pay_as_you_go_time_based', 'payg',
        'payg_tasks', 'payg',
        'eor', 'eor',
        'employee', 'eor',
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
    ec.first_deposit_paid_at,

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
    current_date as dbt_updated_at,
    {{ dbt_utils.generate_surrogate_key(['c.contract_id', 'd.date']) }} as contract_key
from
    contracts c
    join {{ ref('dim_date') }} d
        on d.date >= c.valid_from::date
        and d.date < ifnull(c.valid_to::date, dateadd(d, 1, current_date))

    left join {{ ref('dim_team') }} t
        on c.team_id = t.team_id
    left join {{ ref('base_profile_organization_contract_mapping') }} po
        on ifnull(c.client_profile_id, c.creator_profile_id) = po.profile_id
        and c.contract_id = ifnull(po.contract_id, c.contract_id)
        and po.profile_type = 'client'
        and t.organization_id is null

    left join {{ active_snapshot('seniority_snapshot') }} s
        on c.seniority_id = s.seniority_id

    left join {{ ref('stg_deel_public__shield_contracts') }} sc  -- Should this show changes? In case of a contract moving from non-shileded to shielded
        on sc.contract_id = c.contract_id

    -- for a more accurate representation we should have eor contract changes
    left join {{ ref('base_eor_contracts') }} ec
        on c.contract_id = ec.contract_id

    left join {{ ref('sf_account_owner_history') }} as sf
        on t.organization_id = sf.organization_id
        and iff(c.contract_type = 'eor', ifnull(ec.first_deposit_paid_at, c.effective_date), c.effective_date)::date = sf.date

where
    d.date <= current_date
order by
    d.date,
    c.contract_id
