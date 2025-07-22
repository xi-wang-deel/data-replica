view: derived_pyg_migration_tags {
    derived_table: {
      sql: with pyg_company_tag as (
select organization_id, tag_name
from analytics.platform.fact_admin_tags
where 1=1
    and tag_name in ('payasia',
        'iws - pyg migration',
        'pb - pyg migration',
        'phq - pyg migration'
        )
    and organization_id is not null)

, migration_status_tag as (
select organization_id, tag_name
from analytics.platform.fact_admin_tags
where 1=1
    and tag_name in ('pyg expenses blocked',
        'pyg payroll blocked',
        'pyg time off blocked',
        'pyg treasury blocked'
        )
    and organization_id is not null)


select c.organization_id
        , c.tag_name as pyg_company_tag_name
        , s.tag_name as pyg_migration_status_tag_name
from pyg_company_tag c
    left join migration_status_tag s
        on s.organization_id = c.organization_id

        ;;
    }


    dimension: organization_id {
      type: string
      sql: ${TABLE}."ORGANIZATION_ID" ;;
    }

    dimension: pyg_company_tag_name {
      type: string
      sql: ${TABLE}."PYG_COMPANY_TAG_NAME" ;;
    }

    dimension: pyg_migration_status_tag_name {
      type: string
      sql: ${TABLE}."PYG_MIGRATION_STATUS_TAG_NAME" ;;
    }


}
