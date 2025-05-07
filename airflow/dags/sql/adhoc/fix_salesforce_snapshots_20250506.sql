delete from transformation.stg_salesforce_deel.stg_salesforce_deel__accounts_daily
where partition_date = '2025-05-06';

delete from transformation.stg_salesforce_deel.stg_salesforce_deel__opportunities_daily
where partition_date = '2025-05-06';
