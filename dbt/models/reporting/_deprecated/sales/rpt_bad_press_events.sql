-- rpt_bad_press_events

{{ config(
    materialized = 'incremental',
    unique_key = 'uid',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    tags = ["daly"],
    enabled = false
) }}

/*
    This model was used to identify events that were flagged as bad press.
    It is no longer used and is deprecated.
*/

{% set max_date_query %}
    select max(event_date) as max_date from {{ this }}
{% endset %}

{% if is_incremental() %}
    {% set max_date = run_query(max_date_query).columns[0].values()[0] %}
    {# {% set max_date = '2023-01-01' %} #}
{% else %}
    {% set max_date = '2023-01-01' %}
{% endif %}

{% do log("Max date is: " ~ max_date, info=True) %}

with

kws as (
    select
        'Labor Law Controversy' as pr_event,
        '2023-06-01'::date as timeframe_start,
        '2023-12-01'::date as timeframe_end,
        array_construct(
            'labor department',
            'california labor',
            'state senator',
            'steve padilla',
            'labor and workforce development',
            'worker misclassified',
            'labor violation'
        ) as keywords_list

    union all

    select
        'Forex Funds Regulatory Entanglement' as pr_event,
        '2023-08-01'::date as timeframe_start,
        '2024-02-01'::date as timeframe_end,
        array_construct(
            'myforexfunds',
            ' mff ',
            'forex fraud',
            'prop trading',
            ' cftc ',
            'regulatory crackdown',
            ' ponzi ',
            'finance magnates',
            'compliance issue',
            'fraudulent payouts'
        ) as keywords_list

    union all

    select
        'RICO Lawsuit' as pr_event,
        '2024-12-01'::date as timeframe_start,
        current_date as timeframe_end,
        array_construct(
            'RICO ',
            'money laundering',
            ' AML ',
            'sanctions',
            'tinkoff',
            'illegal payments',
            'fraud lawsuit',
            'surge capital',
            'russian bank',
            'court case',
            'class action',
            'payroll-startup-deel-accused-of-laundering'
        ) as keywords_list

    union all

    select
        'General PR' as pr_event,
        '2023-01-01'::date as timeframe_start,
        current_date as timeframe_end,
        array_construct(
            'bad press',
            'negative press',
            'media coverage',
            'public scrutiny',
            'external pressure',
            'concerns about deel',
            'baseless',
            'under fire',
            'defamation',
            'in the news',
            'reputation damage',
            'www.theinformation.com'
        ) as keywords_list
),

calls as (
    select
        'call' as event_type,
        ct.conversation_key::string as event_key,
        cc.object_type::string as link_to_type,
        cc.object_id::string as link_to_id,
        c.call_start_date::date as event_date,
        ct.transcript::string as event_text

    from transformation.stg_gong_deel.stg_gong_data_cloud__call_transcripts as ct
        left join transformation.stg_gong_deel.stg_gong_data_cloud__calls as c
            on ct.conversation_key = c.conversation_key
        left join transformation.stg_gong_deel.stg_gong_data_cloud__conversation_contexts as cc
            on ct.conversation_key = cc.conversation_key
    where
        c.call_start_date::date > '{{ max_date }}'::date
        and c.call_start_date::date < '{{ max_date }}'::date + interval '2 months'
        and cc.object_type in ('opportunity', 'account')
),

emails as (
    select
        'email' as event_type,
        id::string as event_key,
        case
            when left(what_id, 3) = '001' then 'account'
            when left(what_id, 3) = '006' then 'opportunity'
            when what_id is null then 'contact'
        end::string as link_to_type,
        coalesce(what_id, who_id)::string as link_to_id,
        activity_date::date as event_date,
        description::string as event_text

    from raw.salesforce.task
    where
        task_subtype = 'Email'
        and activity_date > '{{ max_date }}'::date
        and activity_date < '{{ max_date }}'::date + interval '2 months'
        and not _fivetran_deleted
),

events_union as (
    select * from calls
    union all
    select * from emails
),

events_keywords as (

    select
        {{ dbt_utils.generate_surrogate_key(['eu.event_key', 'kws.pr_event']) }} as uid,
        eu.event_type,
        eu.event_key,
        eu.link_to_type,
        eu.link_to_id,
        eu.event_date,
        eu.event_text,

        kws.pr_event,

        boolor_agg(
            eu.event_date between kws.timeframe_start and kws.timeframe_end
            and lower(eu.event_text) ilike '%' || keyword.value::string || '%'
        ) as is_match,
        array_agg(
            distinct iff(
                eu.event_date between kws.timeframe_start and kws.timeframe_end
                and lower(eu.event_text) ilike '%' || keyword.value::string || '%',
                trim(keyword.value),
                null
            )
        ) as keywords

    from events_union as eu
        left join kws on true,
        lateral flatten(input => kws.keywords_list) as keyword
    group by all
    having is_match

)

select * from events_keywords
