view: rpt_d_abm_target_accounts {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_marketing.rpt_d_abm_target_accounts
    -- if prod -- analytics.dbt_marketing.rpt_d_abm_target_accounts
    ;;

    dimension: account_name {
      group_label: "Account Details"
      hidden: yes
      type: string
      sql: ${TABLE}."ACCOUNT_NAME" ;;
    }

  dimension: account_id {
    group_label: "Account Details"
    hidden: yes
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

    dimension: quarter {
      group_label: "Account Details"
      label: "ABM Account: Target Quarter"
      type: string
      sql: ${TABLE}."QUARTER" ;;
    }

    dimension: is_paid_abm_account {
      label: "Flag: Paid Target ABM Account"
      group_label: "Account Details"
      description: "Boolean (Yes / No) to identify Salesforce Account IDs, which are being targeted by paid marketing using Demandbase."
      type: yesno
      sql:  ${TABLE}."IS_PAID_ABM";;
    }

    dimension: is_paid_lifecyle_account {
      label: "Flag: Lifecycle Target ABM Account"
      group_label: "Account Details"
      description: "Boolean (Yes / No) to identify Salesforce Account IDs, which are being targeted by lifecycle marketing using Demandbase."
      type: yesno
      sql:  ${TABLE}."IS_LIFECYCLE_ABM";;
    }
  }
