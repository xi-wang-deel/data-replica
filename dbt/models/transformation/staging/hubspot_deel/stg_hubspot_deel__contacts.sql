-- stg_hubspot_deel__contacts

{{
  config(
    materialized = 'view',
    schema = 'hubspot_deel',
    tags = ['salesforce']
  )
}}

{% set optout_flag_columns = get_column_names_in_table_by_prefix(source('hubspot_deel_data_share', 'objects_contacts'), 'PROPERTY_HS_EMAIL_OPTOUT') %}


with final as (
    select
        -- IDs
        objectid as hubspot_id,

        -- Strings
        property_email as email,
        property_hs_analytics_first_url as first_url,
        property_hs_analytics_last_url as last_url,

        -- Booleans
        -- Dynamically select the columns matching the prefix and create opt out flag
        case
          when
            {% for column in optout_flag_columns %}
              {{ column }} = true
                {% if not loop.last %} or {% endif %}
            {% endfor %}
          then true 
          else false 
        end as has_opted_out,

        -- Timestamps
        property_createdate as created_at,
        property_lastmodifieddate as last_modified_at
    from {{ source('hubspot_deel_data_share', 'objects_contacts') }}
)

select * from final
