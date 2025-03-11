delete from TRANSFORMATION.STG_GAINSIGHT_DEEL.STG_GAINSIGHT_DEEL__COMPANY_HISTORY where organization_id_2_gc = '46043';

insert into TRANSFORMATION.STG_GAINSIGHT_DEEL.STG_GAINSIGHT_DEEL__COMPANY_HISTORY
select *
from TRANSFORMATION.stg_gainsight_deel.stg_gainsight_deel__company_history
where organization_id_2_gc = '46043'
qualify row_number() over (partition by organization_id_2_gc, partition_date order by created_date desc) = 1