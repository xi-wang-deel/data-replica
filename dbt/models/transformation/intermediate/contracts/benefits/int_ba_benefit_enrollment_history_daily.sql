-- int_ba_benefit_enrollment_history_daily

{{ config(
    materialized = 'incremental',
    incremental_strategy = 'merge',
    unique_key = 'unique_key',
    transient = false,
    schema = 'contracts',
    tags = ['daily', 'eor']
) }}

-- General Logic of the model: 
-- Get the full history from int_ba_contract_benefits_history_unified, which acts as a changelog.
-- Convert this changelog into a full date spine per benefit by getting the last available value in the changelog per date.
-- For example: If the changelog has records on June 1 and July 15, all dates in between (June 2, June 3 and so on) will
-- take the values from June 1.


with

-- Date spine. If incremental, only get dates between the current max and today
days as (

    select distinct date
    from {{ ref('int_date') }}
    {% if is_incremental() %}
        where date between (select max(date) from {{ this }}) and current_date
    {% else %}
        where date between '2023-08-01' and current_date -- Snapshots were not available before August 2023
    {% endif %}

),

-- Changelog. If incremental, union the new entries in the changelog with the most recent entries from this model.
-- This assures that all benefits, even those that don't have new changelog entries, are included.
benefits_history as (

    select
        effective_from,
        effective_to,
        enrollment_to_employee_selection_id,
        enrollment_id,
        benefit_id,
        ba_contract_benefit_id,
        employee_selected_provider_id,
        client_selected_provider_id,
        unique_key,
        contract_id,
        contract_oid,
        estimated_enrolled_at,
        status,
        offered_at,
        employee_period_contribution,
        employee_total_contribution,
        client_total_contribution
    from {{ ref('int_ba_contract_benefits_history_unified') }}
    {% if is_incremental() %}
        where effective_from::date between (select max(date) from {{ this }}) and current_date

        union all

        select
            effective_from,
            effective_to,
            enrollment_to_employee_selection_id,
            enrollment_id,
            benefit_id,
            ba_contract_benefit_id,
            employee_selected_provider_id,
            client_selected_provider_id,
            unique_key,
            contract_id,
            contract_oid,
            estimated_enrolled_at,
            status,
            offered_at,
            employee_period_contribution,
            employee_total_contribution,
            client_total_contribution
        from {{ this }}
        where date = (select max(date) from {{ this }})

    {% endif %}

),

-- List of all unique benefits. The unique identifier used for benefits is enrollment_to_employee_selection_id
unique_benefits as (

    select distinct
        enrollment_to_employee_selection_id,
        contract_id,
        employee_selected_provider_id,
        enrollment_id,
        benefit_id
    from benefits_history

),

-- All unique combos of dates and benefits
day_benefit_combos as (

    select distinct
        days.date,
        unique_benefits.enrollment_to_employee_selection_id,
        unique_benefits.enrollment_id,
        unique_benefits.contract_id,
        unique_benefits.employee_selected_provider_id,
        unique_benefits.benefit_id
    from days, unique_benefits
    qualify
        not (
            count_if(unique_benefits.employee_selected_provider_id is not null) over (partition by unique_benefits.enrollment_id, days.date) > 0
            and unique_benefits.employee_selected_provider_id is null
        )

),

-- Per combo of date and benefit, identify the unique key (the enrollment_to_employee_selection_id) of the last record on the changelog.
-- For example, if the changelog has values on June 1 and July 15, use the ID from June 1 for all dates in between.
last_value_keys as (

    select
        m.date,
        m.enrollment_to_employee_selection_id,
        m.enrollment_id,
        m.contract_id,
        m.employee_selected_provider_id,
        m.benefit_id,
        last_value(hist.unique_key ignore nulls)
            over (
                partition by m.enrollment_to_employee_selection_id
                order by m.date, hist.effective_from rows between unbounded preceding and current row
            )
            as id_join_key
    from day_benefit_combos as m
        left join benefits_history as hist
            on
                m.date = date_trunc(day, hist.effective_from)
                and m.enrollment_to_employee_selection_id = hist.enrollment_to_employee_selection_id
    qualify id_join_key is not null

),

-- Join to fill values using the last record on the change log.
final as (

    select distinct
        k.date,
        k.enrollment_to_employee_selection_id,
        k.enrollment_id,
        k.benefit_id,
        hist.ba_contract_benefit_id,
        k.employee_selected_provider_id,
        hist.client_selected_provider_id,
        hist.unique_key as history_unique_key, -- TO-DO: Rename (e.g. changelog_unique_key)
        k.contract_id,
        hist.contract_oid,
        c.organization_id,
        hist.estimated_enrolled_at,
        c.contract_type_main as contract_type,
        case -- Modifications to status
            when
                hist.status not in ('OPTED_OUT_PENDING_PROCESS', 'OPTED_OUT', 'EXPIRED')
                and (
                    c.end_date::date <= k.date -- If contract is terminated
                    or hist.effective_to < k.date -- Or status is effective until a date before the row's date
                )
                then 'NOT_ENROLLED'
            else hist.status
        end as status_final,
        hist.offered_at,
        hist.offered_at is not null as is_offered,
        hist.employee_period_contribution,
        hist.employee_total_contribution,
        hist.client_total_contribution,
        hist.effective_from, -- Original effective_from value from changelog. Not to be confused with date
        hist.effective_to -- Original effective_to value from changelog. Can be less than the date

    from last_value_keys as k
        left join benefits_history as hist
            on k.id_join_key = hist.unique_key
        left join {{ ref('stg_deel_public__contract') }} as c_stg
            on k.contract_id = c_stg.contract_id
        left join {{ ref('int_contracts') }} as c
            on k.contract_id = c.contract_id
    qualify -- Ensure only 1 row per benefit enrollment per date
        row_number()
            over (
                partition by k.enrollment_to_employee_selection_id, k.date
                order by status_final = 'ENROLLED' desc nulls last, hist.effective_from desc nulls last
            )
        = 1

)

select

    -- Primary Key
    {{ dbt_utils.generate_surrogate_key(['date', 'enrollment_to_employee_selection_id']) }} as unique_key,

    -- IDs
    enrollment_to_employee_selection_id,
    enrollment_id,
    benefit_id,
    ba_contract_benefit_id,
    employee_selected_provider_id,
    client_selected_provider_id,
    contract_id,
    contract_oid,
    organization_id,
    history_unique_key,

    -- Strings
    contract_type,
    status_final as status,

    -- Numerics
    employee_period_contribution,
    employee_total_contribution,
    client_total_contribution,

    -- Booleans
    is_offered,

    -- Dates
    date,

    -- Timestamps
    estimated_enrolled_at,
    offered_at,
    effective_from,
    effective_to

from final
