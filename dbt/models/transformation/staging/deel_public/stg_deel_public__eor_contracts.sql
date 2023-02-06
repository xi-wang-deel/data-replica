{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

select * from {{ source('deel_public', 'eorcontracts') }}