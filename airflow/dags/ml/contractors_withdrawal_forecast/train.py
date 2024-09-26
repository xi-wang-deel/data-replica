from resource import getrusage, RUSAGE_SELF

from ml.contractors_withdrawal_forecast.data_operations.data_operations_payin import DataOperationsPayin
from ml.contractors_withdrawal_forecast.data_operations.data_operations_utils import (
    extract_payday, split_train_and_test,
    group_payin_per_month
)
from ml.contractors_withdrawal_forecast.contractors_forecast_model import ContractorsForecastModel
from ml.contractors_withdrawal_forecast.utils.log.log_utils import get_logger
from ml.contractors_withdrawal_forecast.config import (
    REQUIRED_AGG,
    DISPLAY_PLOT,
    DATE_START_TRAINING,
    TARGET_COLUMN,
    LIST_DATE_FORECAST_INTERVAL,
    AGG_COLUMN_FORCE_RUN,
    N_TOP_ACCOUNTS
)


class Train():
    """
    Contractors Withdrawal Forecast model training class.
    """

    def __init__(self, snowflake_credentials: dict) -> None:
        self.snowflake_credentials = snowflake_credentials

        self.logger = get_logger()

        # Build the data operation class, supporting on data wrangling
        self.data_operations_payin = DataOperationsPayin(
            snowflake_credentials=snowflake_credentials
        )
        self.contractors_forecast_model = ContractorsForecastModel(
            snowflake_credentials=snowflake_credentials
        )

    def run(self):
        self.logger.info('==> Starting Model Training run()')

        # Load the data
        df_payin_grouped = self.data_operations_payin.load_and_prepare_pay_in()

        # Prepare the list of iteration.
        list_agg, list_payment_cycle_scale, list_contract_type = self.data_operations_payin.get_iter_list(
            df_payin_grouped,
            n_top=N_TOP_ACCOUNTS
        )

        if len(AGG_COLUMN_FORCE_RUN) > 0:
            list_agg = AGG_COLUMN_FORCE_RUN
        else:
            list_agg = list_agg

        list_errors = []

        for agg_iter in list_agg:
            df_payin_filter_grouped = self.data_operations_payin.filter_inactive_agg(df_payin_grouped, agg_iter)

            for date_forecast_interval_tuple in LIST_DATE_FORECAST_INTERVAL:
                date_forecast_lower_bound, date_forecast_upper_bound = date_forecast_interval_tuple

                for payment_cycle_scale in list_payment_cycle_scale:

                    for contract_type in list_contract_type:
                        if contract_type == 'milestone':
                            payment_cycle_scale = 'not_available'

                        self.logger.info(
                            f'-- Start process for date_forecast_lower_bound: {date_forecast_lower_bound}, date_forecast_upper_bound: {date_forecast_upper_bound}, agg_iter: {agg_iter}, payment_cycle_scale: {payment_cycle_scale}, contract_type: {contract_type}'  # noqa E501
                        )
                        # We are only training a model of the payment cycle scale monthly and contract type payg
                        if not self.contractors_forecast_model.is_iter_to_train(payment_cycle_scale, contract_type):
                            self.logger.info('Payment cycle scale and contract type not matching with expected filter. Continue.')  # noqa E501
                            continue

                        df_payin_current = self.data_operations_payin.filter_current_iter(
                            df_payin_filter_grouped,
                            agg_iter,
                            payment_cycle_scale,
                            contract_type
                        )

                        try:
                            # Case where we want to train the model for milestone contract
                            if contract_type == 'milestone':
                                df_train, df_test = split_train_and_test(
                                    df_payin_current,
                                    date_forecast_lower_bound,
                                    date_forecast_upper_bound
                                )
                                trained_model = self.contractors_forecast_model.fit_neural_prophet_milestone(
                                    df_train,
                                    date_forecast_interval_tuple,
                                    display_plot=DISPLAY_PLOT
                                )
                            else:  # Otherwise, we train the model for payg monthly
                                df_payin_current = extract_payday(df_payin_current, 'created_day', TARGET_COLUMN,
                                                                  payment_cycle_scale, DATE_START_TRAINING,
                                                                  date_forecast_upper_bound)
                                df_payin_current = group_payin_per_month(df_payin_current)
                                df_train, df_test = split_train_and_test(df_payin_current, date_forecast_lower_bound,
                                                                         date_forecast_upper_bound)
                                trained_model = self.contractors_forecast_model.train_neural_prophet_payday(
                                    df_train,
                                    display_plot=DISPLAY_PLOT
                                )

                            self.contractors_forecast_model.save_model(
                                trained_model,
                                model_name=self.contractors_forecast_model.build_model_name(
                                    date_forecast_lower_bound,
                                    date_forecast_upper_bound,
                                    REQUIRED_AGG,
                                    agg_iter,
                                    payment_cycle_scale,
                                    contract_type
                                )
                            )
                        except Exception as e:
                            self.logger.info(
                                f'Error in the inference of date_forecast_lower_bound: {date_forecast_lower_bound}, date_forecast_upper_bound: {date_forecast_upper_bound}, agg_iter: {agg_iter}, payment_cycle_scale: {payment_cycle_scale}, contract_type: {contract_type}'  # noqa E501
                            )
                            self.logger.info(e)
                            list_errors.append({'date_forecast_lower_bound': date_forecast_lower_bound,
                                                'date_forecast_upper_bound': date_forecast_upper_bound,
                                                'agg_iter': agg_iter,
                                                'payment_cycle_scale': payment_cycle_scale,
                                                'contract_type': contract_type})
        self.logger.info(f'Errors in the training - number of errors: {len(list_errors)} - {list_errors}')
        self.logger.info(f' ==> End of run() -- {getrusage(RUSAGE_SELF).ru_maxrss} bytes used {getrusage(RUSAGE_SELF).ru_maxrss / 10 ** 9} GB')  # noqa E501
