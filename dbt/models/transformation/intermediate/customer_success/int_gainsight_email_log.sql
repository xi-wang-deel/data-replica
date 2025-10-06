-- int_gainsight_email_log.sql

{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['gainsight']
  )
}}

with

email_log as (
    select *

    from {{ ref('stg_gainsight_deel__email_log') }}
),

gs_company as (
    select
        gs_company_id,
        sf_account_id as account_id,
        organization_id

    from {{ ref('stg_gainsight_deel__company') }}
),

final as (
    select
        -- IDs --
        el.email_log_id,
        el.gs_company_id,
        gc.account_id,
        gc.organization_id,

        -- Strings --
        el.sender_email_address,
        el.sender_name,
        el.recipient_email_address,
        el.recipient_name,
        el.email_template_name,
        el.source,
        el.source_name,

        -- Booleans --
        el.is_sent,
        el.has_bounced,
        el.is_opened,
        el.is_link_clicked,
        el.is_automated,

        -- Dates --
        el.send_date,
        el.bounce_date,
        el.first_open_date,
        el.last_open_date,
        el.last_link_click_date,

        -- Timestamps --
        el.send_timestamp,
        el.bounce_timestamp,
        el.first_open_timestamp,
        el.last_open_timestamp,
        el.last_link_click_timestamp

    from
        email_log as el
        left join gs_company as gc
            on el.gs_company_id = gc.gs_company_id
)

select *

from final