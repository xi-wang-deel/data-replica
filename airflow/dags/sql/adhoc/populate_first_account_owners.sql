delete from transformation.salesforce.int_salesforce_first_account_owners where 1 = 1;

insert into transformation.salesforce.int_salesforce_first_account_owners (
    select
        account_id,
        min(first_account_owner_id) as first_account_owner_id,
        current_timestamp as updated_at
    from transformation.salesforce.int_salesforce_accounts_daily
    group by 1
);
