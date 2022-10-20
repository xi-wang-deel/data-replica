include: "/looker/views/dbt_treasury/base/dim_treasury_account.view.lkml"

view: +dim_treasury_account {

  dimension: is_investment_account {
    type: yesno
    sql: iff(${account_use} in ('Investment - Long term', 'Investment - Short term', 'Corporate Account'), true, false) ;;
    description: "Custom definition for TMS to exclude investment accounts"
  }

}
