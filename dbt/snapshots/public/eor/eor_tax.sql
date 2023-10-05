{% snapshot eor_tax_snapshot %} -- should this be eor?

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'eor_tax_data_id',
    strategy = 'check',
    check_cols = 'all',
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
    _fivetran_synced
from
    {{ source('deel_public', 'eortaxdata') }}

{% endsnapshot %}
