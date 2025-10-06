-- stg_gainsight_deel__email_log.sql

{{
  config(
    materialized = 'view',
    schema = 'gainsight_deel',
    tags = ['gainsight']
  )
}}

with

final as (
    select
        -- IDs --
        gsid as email_log_id,
        gs_company_id,

        -- Strings --
        from_email_id as sender_email_address,
        from_name as sender_name,
        email_id as recipient_email_address,
        name as recipient_name,
        email_template_name,
        source,
        source_name,

        -- Booleans --
        coalesce(is_sent = 'YES', false) as is_sent,
        coalesce(bounce_ddate is not null, false) as has_bounced,
        coalesce(is_opened = 'YES', false) as is_opened,
        coalesce(link_clicked_date is not null, false) as is_link_clicked,
        coalesce(sent_by = 'Automated Email', false) as is_automated,

        -- Dates --
        sent_date::date as send_date,
        bounce_ddate::date as bounce_date,
        first_open_date::date as first_open_date,
        last_opened_date::date as last_open_date,
        link_clicked_date::date as last_link_click_date,

        -- Timestamps --
        sent_date as send_timestamp,
        bounce_ddate as bounce_timestamp,
        first_open_date as first_open_timestamp,
        last_opened_date as last_open_timestamp,
        link_clicked_date as last_link_click_timestamp

    from {{ source('gainsight_customer_success', 'email_log_v_2') }}
  
    where _fivetran_deleted = false
)

select *

from final