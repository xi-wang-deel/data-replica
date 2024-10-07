-- deel_mobility_quotes.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'quote_id',
    enabled = false,
    tags = ['hourly']
  )
}}

with events as (
    select
        event_id,
        process_id,
        details['status']::string as status,
        created_at as status_changed_at
    from {{ ref('stg_deel_mobility__event_log') }}
    where type = 'STATUS'
),

wav_via_events as (
    select
        wav.id,
        wav.applicant_id,
        'WORK_AUTHORIZATION_VERIFICATION' as process_type,
        e.status,
        e.status_changed_at
    from
        {{ ref('stg_deel_mobility__work_authorization_verifications') }} as wav
        left join events as e
            on wav.id = e.process_id

    union

    select
        via.id,
        via.applicant_id,
        'VISA_IMMIGRATION_ASSESSMENT' as process_type,
        e.status,
        e.status_changed_at
    from
        {{ ref('stg_deel_mobility__visa_immigration_assessments') }} as via
        left join events as e
            on via.id = e.process_id
),

status_on_quote_creation as (
    select
        q.quote_id,
        wve.id,
        wve.process_type,
        wve.status_changed_at,
        wve.status
    from
        {{ ref('stg_deel_mobility__quote') }} as q
        left join {{ ref('stg_deel_mobility__contracts') }} as c
            on q.contract_id = c.id
        left join {{ ref('stg_deel_mobility__visa_applicants') }} as a
            on c.applicant_id = a.id
        left join wav_via_events as wve
            on
                a.id = wve.applicant_id
                and q.process_type = wve.process_type
                and (q.created_at >= wve.status_changed_at or wve.status_changed_at is null)
    qualify row_number() over (partition by q.quote_id order by wve.status_changed_at desc nulls last) = 1
),

final as (
    select
        q.quote_id,
        c.contract_oid,
        stg_c.contract_id,
        q.invoice_id,
        sqc.id as related_ticket_id,
        sqc.process_type as related_ticket_type,
        sqc.status as related_ticket_status_on_quote_creation,
        q.status,
        q.process_type,
        q.description,
        q.note,
        q.monthly_fee,
        coalesce(fi.issued_at is not null, false) as is_invoice_issued,
        fi.is_paid as is_invoice_paid,
        q.quote_processed_at,
        q.quote_accepted_at,
        fi.issued_at as invoice_issued_at,
        fi.paid_at as invoice_paid_at,
        q.created_at,
        q.updated_at
    from
        {{ ref('stg_deel_mobility__quote') }} as q
        left join {{ ref('stg_deel_mobility__contracts') }} as c
            on q.contract_id = c.id
        left join {{ ref('stg_deel_public__contract') }} as stg_c
            on c.contract_oid = stg_c.contract_oid
        left join status_on_quote_creation as sqc
            on q.quote_id = sqc.quote_id
        left join {{ ref('base_invoices') }} as fi
            on q.invoice_id = fi.invoice_id

)

select *
from final
