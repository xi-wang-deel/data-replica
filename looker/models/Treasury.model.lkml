connection: "snowflake_analytics"

include: "../views/DBT_TREASURY/*.view.lkml"

 explore: financial_account {
   from: dim_treasury_account
   join: financial_institution {
     from:  dim_treasury_financial_institution
     relationship: many_to_one
     sql_on:  ${financial_account.financial_institution_id} = ${financial_institution.financial_institution_id} ;;
   }

   join: legal_entity {
     from:  dim_treasury_deel_entity
     relationship: many_to_one
     sql_on: ${financial_account.treasury_legal_entity_id} = ${legal_entity.treasury_legal_entity_id} ;;
   }

   join: balances {
     from:  fact_treasury_balances
     relationship: many_to_one
     sql_on: ${financial_account.financial_account_id} = ${balances.financial_account_id} ;;
   }

   join: transactions {
      from: fact_treasury_transactions
      relationship: many_to_one
      sql_on: ${financial_account.financial_account_id} = ${transactions.financial_account_id} ;;
   }

   join: transaction_tags {
     type:left_outer
     from: fact_transaction_tags
     relationship: many_to_one
     sql_on:  ${transaction_tags.financial_transaction_id} = ${transaction_tags.financial_transaction_id};;
   }

 }
