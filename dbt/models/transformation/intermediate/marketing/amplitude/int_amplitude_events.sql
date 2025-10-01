-- int_amplitude_events

{{ config(
    schema = 'marketing',
    materialized = 'incremental',
    transient = false,
    unique_key = 'event_uuid',
    on_schema_change='sync_all_columns',
    incremental_predicates = ['DBT_INTERNAL_DEST.event_at = DBT_INTERNAL_SOURCE.event_at'],
    tags = ['salesforce'],
    cluster_by = ['date_trunc(\'month\', event_at)', 'date_trunc(\'day\', event_at)', 'date_trunc(\'hour\', event_at)']
) }}

with events as (
    select *
    from {{ ref('stg_amplitude__events') }}
    where
        event_at::date <= current_date
        -- Filter out dirty events from the future, so that they don't throw off max(session_date) in the next step
    {% if is_incremental() %}  --noqa
        and event_at >= (select max(event_at)::date from {{ this }}) - interval '1 day' --noqa
    {% endif %}  --noqa
),

final as (
    select
        -- IDs
        event_uuid,
        amplitude_id,
        session_id,
        _session_id,
        device_id,
        organization_id,
        organization_uuid,
        user_uuid,
        user_id,
        profile_uuid,
        contractor_profile_uuid,
        client_profile_uuid,
        employee_profile_uuid,
        direct_employee_profile_uuid,
        hris_employee_profile_uuid,
        peo_employee_profile_uuid,
        profile_id,
        zendesk_ticket_id,
        agent_id,
        -- this is a workaround to fetch all profile_ids in one column
        coalesce(try_to_number(contractor_profile_uuid::varchar), try_to_number(client_profile_uuid::varchar), profile_id) as combined_profile_id,
        try_to_number(entity_id) as entity_id,
        optimizely_experiment_id,
        optimizely_variation_id,
        report_id,
        dashboard_id,

        -- Strings
        page_domain,
        page_location,
        page_path,
        page_url,
        page_title,
        page_url_query,
        event_type,
        account_type,
        country,
        region,
        city,
        response_value,
        agent_name,
        agent_email,
        prompt_type,
        prompt,
        category,
        event_area,
        event_action,
        event_category,
        product,
        event_product,
        slide_name,
        article_name,
        contract_oid,
        contract_type,
        type_of_worker,
        feature,
        widget_name,
        menu_button,
        upsell_product,
        campaign_name,
        cta_name,
        details,
        page_product,
        payroll_product,
        optimizely_experiment_name,
        optimizely_variation_name,
        report_name,

        -- Booleans
        is_deel_internal,

        -- Timestamps
        event_at,
        client_event_at
    from events
)

select * from final
