-- int_payout_requests_enriched.sql

{{
  config(
    materialized = 'table',
    unique_key = 'payout_request_id',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

{%- set payout_request_actions =
    [
        'CREATED', 'APPROVED', 'PAYMENT_DONE'
    ]
-%}

-- getting first and last date for action defined in set above
with payout_request_source as (
    select * from {{ ref('stg_deel_employment__payout_requests') }}
),

request_changelog as (
    select
        payout_request_id,
        {% for action in payout_request_actions %}
            min(case when action = '{{ action }}' then created_at end) as first_request_{{ action | lower }}_at, --noqa
            max(case when action = '{{ action }}' then created_at end) as last_request_{{ action | lower }}_at --noqa
            {% if not loop.last %},{% endif %}
        {% endfor %}
    from {{ ref('stg_deel_employment__payout_request_changelogs') }}
    group by 1
),

payout_request_payment_timeliness as (
    select
        pr.payout_request_id,
        case
            when pr.due_date is null and changelog.last_request_payment_done_at is null then 'missing_due_date_and_not_paid'
            when pr.due_date is null and changelog.last_request_payment_done_at is not null then 'missing_due_date_and_paid'
            when changelog.last_request_payment_done_at is null
                then
                    case
                        when datediff(day, current_date(), pr.due_date) = 0 then 'due_today'
                        when datediff(day, current_date(), pr.due_date) < 0 then 'overdue'
                        when datediff(day, current_date(), pr.due_date) > 0 then 'due_later'
                    end
            when pr.due_date is not null and changelog.last_request_payment_done_at is not null then
                case
                    when datediff(day, changelog.last_request_payment_done_at, pr.due_date) = 0 then 'on_time'
                    when datediff(day, changelog.last_request_payment_done_at, pr.due_date) < 0 then 'late'
                    when datediff(day, changelog.last_request_payment_done_at, pr.due_date) > 0 then 'early'
                end
        end as payout_request_payment_timeliness
    from payout_request_source as pr
        left join request_changelog as changelog
            on pr.payout_request_id = changelog.payout_request_id
),

final as (
    select
        -- IDs
        pr.payout_request_id,
        pr.payout_package_id,
        pr.payroll_event_id,
        pr.third_party_id,
        pr.contract_oid,
        pr.employee_id,

        -- Strings
        pr.counterparty_name,
        pr.bank_reference,
        pr.status,
        timeliness.payout_request_payment_timeliness,
        pr.third_party_default_payer,
        pr.informational_status,

        -- Numerics
        pr.amount,

        -- Booleans

        -- Dates
        pr.due_date as payout_request_due_date,

        -- Timestamps
        {% for action in payout_request_actions %}
            changelog.first_request_{{ action | lower }}_at,
            changelog.last_request_{{ action | lower }}_at,
        {% endfor %}
        pr.deleted_at as payout_request_deleted_at

    from payout_request_source as pr
        left join request_changelog as changelog
            on pr.payout_request_id = changelog.payout_request_id
        left join payout_request_payment_timeliness as timeliness
            on pr.payout_request_id = timeliness.payout_request_id
)

select *
from final
