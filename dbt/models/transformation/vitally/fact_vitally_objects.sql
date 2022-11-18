{{
  config(
    materialized = 'table',
    schema = 'vitally',
    unique_key = 'vitally_object_id',
    tags = ['hourly']
  )
}}

with vitally_objects as (
    select *
    from {{ ref('int_vitally_objects') }}
),

vitally_categories as (
    select *
    from {{ ref('stg_vitally_api__category') }}
),

vitally_admins as (
    select *
    from {{ ref('stg_vitally_api__admins') }}
),

vitally_accounts as (
    select *
    from {{ ref('stg_vitally_api__accounts') }}
)

select
    vo.vitally_object_id,
    vac.organization_id,
    vo.category_id,
    vo.assignee_id,
    vad.name as assignee_name,
    vad.email as assignee_email, -- include emails for join to internal Deel employees
    vcat.name as category_name,
    vo.type,
    vo.vitally_link,
    vo.title,
    vo.description,
    vo.tags,
    vo.project_name,
    vo.due_date,
    vo.completed_date,
    vo.created_at
from vitally_objects vo
    left join vitally_categories vcat
        on vcat.category_id = vo.category_id
    left join vitally_admins vad
        on vad.user_id = vo.assignee_id
    left join vitally_accounts vac
        on vac.account_id = vo.account_id
