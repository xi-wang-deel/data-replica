
{% snapshot google_sheets_deel__master_country_teams_snapshot %}

{{ config(
    tags = ['daily'],
    target_schema = 'google_sheets_deel',
    unique_key = 'country_code',
    strategy = 'check',
    check_cols = ['prm', 'prm_back_up', 'cfm']
  )
}}

select
    country_code_ as country_code,
    country_name_ as country_name,
    prm,
    prm_back_up_ as prm_back_up,
    cfm,
    _fivetran_synced as data_ingested_at

from
    {{ source('google_sheets', 'master_country_teams') }}

{% endsnapshot %}
