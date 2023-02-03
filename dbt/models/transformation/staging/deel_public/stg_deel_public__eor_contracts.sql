{{
  config(
    materialized = 'view',
  )
}}

select * from {{ source('deel_public', 'eorcontracts') }}