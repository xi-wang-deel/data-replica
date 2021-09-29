{% snapshot eor_tax_snapshot %} -- should this be eor?

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'eor_tax_data_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select 
    id as eor_tax_data_id,
    type,
    name as company_name,
    companytype as company_type,
    country,
    countryofincorporation as country_of_incorporation,
    address,
    state,
    city,
    zip,
    chapterfourstats as chapter_four_stats,
    signer,
    identificationnumber as identification_number,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_public', 'eortaxdata') }}

{% endsnapshot %}
