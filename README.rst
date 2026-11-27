TradeTide
=========

.. image:: https://raw.githubusercontent.com/MartinPdeS/TradeTide/HEAD/docs/images/logo.png
   :alt: TradeTide logo
   :width: 100%

.. list-table::
   :width: 100%
   :widths: 35 65
   :header-rows: 1

   * - Badge
     - Status
   * - Python versions
     - |mps-python|
   * - Documentation
     - |mps-docs|
   * - Tests
     - |mps-ci| |mps-coverage|
   * - PyPI
     - |mps-pypi| |mps-downloads|
   * - Conda
     - |mps-conda| |mps-conda-downloads| |mps-conda-release|

A package for stocks market backtesting.

Backtest a trading strategy against historical prices, then inspect its trade ledger,
equity, and drawdown. The example uses bundled EUR/USD data, so it can run without a
data-provider account.

See the `usage guide <https://github.com/MartinPdeS/TradeTide/blob/HEAD/USAGE.rst>`__ for further examples and implementation details.
Open the `project notebook in Colab <https://colab.research.google.com/github/MartinPdeS/TradeTide/blob/master/notebook.ipynb>`__.

.. figure:: https://raw.githubusercontent.com/MartinPdeS/TradeTide/HEAD/docs/images/gui-strategy-workspace.png

   Strategy configuration in the local research workspace.

Installation
------------

Requires Python ``>=3.10``.

.. code-block:: console

   $ python -m pip install TradeTide

Install from the ``martinpdes`` Conda channel:

.. code-block:: console

   $ conda install -c martinpdes tradetide

For an editable source installation:

.. code-block:: console

   $ git clone https://github.com/MartinPdeS/TradeTide.git
   $ cd TradeTide
   $ python -m pip install -e .

Run a backtest on bundled EUR/USD data
--------------------------------------

.. code-block:: python

   """
   Your First FX Backtest
   ======================

   This tutorial runs a complete, reproducible FX backtest with TradeTide.  It
   uses the bundled EUR/USD data, so no data-provider account or download is
   required.  The strategy is deliberately small: Bollinger Bands identify
   potential mean-reversion entries, while fixed take-profit and stop-loss levels
   make the risk rules explicit.

   The result is a compact four-panel report showing price and signals, equity,
   open positions, and drawdown.  It is an example workflow—not investment advice
   or a claim about live-trading performance.
   """

   # %%
   # Imports
   # -------
   #
   # The public API keeps the essential pieces together: market data, an
   # indicator-backed strategy, exit rules, capital management, and a backtester.

   from TradeTide import Backtester, BacktestResult, Currency, Market, Strategy
   from TradeTide import capital_management, exit_strategy
   from TradeTide import BollingerBands
   from TradeTide.times import days, minutes


   # %%
   # Load bundled market data
   # ------------------------
   #
   # ``time_span`` can be a ``timedelta`` (as used here) or a compact duration
   # string such as ``"3d 6h"``.  TradeTide ships samples for EUR/USD, GBP/USD,
   # CHF/USD, JPY/USD, and CAD/USD.

   market = Market()
   market.load_from_database(
       currency_0=Currency.EUR,
       currency_1=Currency.USD,
       time_span=5 * days,
   )


   # %%
   # Define the signal rule
   # ----------------------
   #
   # Bollinger Bands compare price with a rolling average and its volatility band.
   # Adding the indicator to a strategy lets the backtester derive trade signals
   # from it.

   strategy = Strategy()
   strategy.add_indicator(BollingerBands(window=30 * minutes, multiplier=2.0))


   # %%
   # Set risk and sizing rules
   # -------------------------
   #
   # Keep the example's assumptions visible.  ``Static`` exits each position at a
   # four-pip stop loss or take profit; ``FixedLot`` caps both individual size and
   # simultaneous exposure.

   risk_rules = exit_strategy.Static(stop_loss=4, take_profit=4)
   position_sizing = capital_management.FixedLot(
       capital=100_000,
       fixed_lot_size=10_000,
       max_capital_at_risk=10_000,
       max_concurrent_positions=1,
   )


   # %%
   # Run and inspect the backtest
   # ----------------------------
   #
   # ``run`` performs signal evaluation, position handling, and portfolio
   # simulation.  The chart is a useful first sanity check; evaluate strategies on
   # appropriate out-of-sample data before making any trading decision.

   backtester = Backtester(
       strategy=strategy,
       market=market,
       exit_strategy=risk_rules,
       capital_management=position_sizing,
   )
   backtester.run()
   result = BacktestResult.from_portfolio(backtester.portfolio)
   result.plot_equity_drawdown()

Documentation
-------------

Use the `TradeTide documentation <https://martinpdes.github.io/TradeTide/>`__ to work through
examples and look up the inputs and return values of individual functions.

Contributing
------------

Bug reports, worked examples, and documentation corrections are welcome.
To set up a development checkout and run the tests, follow the `contributing guide <https://github.com/MartinPdeS/TradeTide/blob/HEAD/CONTRIBUTING.md>`__.

Contact
-------

For questions, contact `Martin Poinsinet de Sivry-Houle <mailto:martin.poinsinet.de.sivry@gmail.com?subject=TradeTide>`__.

License
-------

See the `TradeTide license <https://github.com/MartinPdeS/TradeTide/blob/HEAD/LICENSE>`__ for terms of use.

.. |mps-python| image:: https://img.shields.io/pypi/pyversions/tradetide.svg
   :alt: Supported Python versions
   :target: https://pypi.org/project/tradetide/

.. |mps-pypi| image:: https://img.shields.io/pypi/v/tradetide.svg
   :alt: PyPI version
   :target: https://pypi.org/project/tradetide/

.. |mps-downloads| image:: https://img.shields.io/pypi/dm/tradetide.svg
   :alt: Monthly PyPI downloads
   :target: https://pypistats.org/packages/tradetide

.. |mps-docs| image:: https://github.com/MartinPdeS/TradeTide/actions/workflows/deploy_documentation.yml/badge.svg
   :alt: Documentation
   :target: https://martinpdes.github.io/TradeTide/

.. |mps-ci| image:: https://github.com/MartinPdeS/TradeTide/actions/workflows/tests.yml/badge.svg
   :alt: Tests
   :target: https://github.com/MartinPdeS/TradeTide/actions/workflows/tests.yml

.. |mps-coverage| image:: https://raw.githubusercontent.com/MartinPdeS/TradeTide/python-coverage-comment-action-data/badge.svg
   :alt: Test coverage
   :target: https://htmlpreview.github.io/?https://github.com/MartinPdeS/TradeTide/blob/python-coverage-comment-action-data/htmlcov/index.html

.. |mps-conda| image:: https://anaconda.org/martinpdes/tradetide/badges/version.svg
   :alt: Anaconda version
   :target: https://anaconda.org/martinpdes/tradetide

.. |mps-conda-downloads| image:: https://anaconda.org/martinpdes/tradetide/badges/downloads.svg
   :alt: Anaconda downloads
   :target: https://anaconda.org/martinpdes/tradetide

.. |mps-conda-release| image:: https://anaconda.org/martinpdes/tradetide/badges/latest_release_relative_date.svg
   :alt: Latest Anaconda release
   :target: https://anaconda.org/martinpdes/tradetide
