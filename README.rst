TradeTide
=========

.. image:: https://raw.githubusercontent.com/MartinPdeS/TradeTide/HEAD/docs/images/logo-light.svg#gh-light-mode-only
   :alt: TradeTide logo
   :width: 100%

.. image:: https://raw.githubusercontent.com/MartinPdeS/TradeTide/HEAD/docs/images/logo-dark.svg#gh-dark-mode-only
   :alt: TradeTide logo
   :width: 100%

A package for stocks market backtesting.

|mps-pypi| |mps-downloads| |mps-pypi-release|

|mps-conda| |mps-conda-downloads| |mps-conda-release|

Backtest a trading strategy against historical prices, then inspect its trade ledger,
equity, and drawdown. The example uses bundled EUR/USD data, so it can run without a
data-provider account.

See the `usage guide <https://github.com/MartinPdeS/TradeTide/blob/HEAD/USAGE.rst>`__ for further examples and implementation details.
Open the `project notebook in Colab <https://colab.research.google.com/github/MartinPdeS/TradeTide/blob/master/notebook.ipynb>`__.

|mps-docs| |mps-python|

.. figure:: https://raw.githubusercontent.com/MartinPdeS/TradeTide/HEAD/docs/images/gui-strategy-workspace.png

   Strategy configuration in the local research workspace.

Installation
------------

Requires Python ``>=3.10``.

**PyPI**

.. code-block:: bash

   python -m pip install TradeTide

**Conda · martinpdes channel**

.. code-block:: bash

   conda install -c martinpdes tradetide

Run a backtest on bundled EUR/USD data
--------------------------------------

This tutorial runs a complete, reproducible FX backtest with TradeTide.  It
uses the bundled EUR/USD data, so no data-provider account or download is
required.  The strategy is deliberately small: Bollinger Bands identify
potential mean-reversion entries, while fixed take-profit and stop-loss levels
make the risk rules explicit.

.. code-block:: python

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

   # %%
   result.plot_equity_drawdown()

`View the example source <https://github.com/MartinPdeS/TradeTide/blob/HEAD/docs/examples/quickstart_backtest.py>`__.

Documentation
-------------

Use the `TradeTide documentation <https://martinpdes.github.io/TradeTide/>`__ to work through
examples and look up the inputs and return values of individual functions.

Contributing
------------

|mps-ci| |mps-coverage|

For an editable source installation:

.. code-block:: bash

   git clone https://github.com/MartinPdeS/TradeTide.git
   cd TradeTide
   python -m pip install -e .

For development setup, tests, and pull requests, see the `contributing guide <https://github.com/MartinPdeS/TradeTide/blob/HEAD/CONTRIBUTING.md>`__.

Contact
-------

For questions, contact `Martin Poinsinet de Sivry-Houle <mailto:martin.poinsinet.de.sivry@gmail.com?subject=TradeTide>`__.

License
-------

Read the `TradeTide license <https://github.com/MartinPdeS/TradeTide/blob/HEAD/LICENSE>`__.

.. |mps-python| image:: https://img.shields.io/pypi/pyversions/tradetide.svg?style=flat&labelColor=282D35&logoColor=white&label=Python&logo=python&color=505E70
   :height: 22px
   :alt: Supported Python versions
   :target: https://pypi.org/project/tradetide/

.. |mps-pypi| image:: https://img.shields.io/pypi/v/tradetide.svg?style=flat&labelColor=282D35&logoColor=white&label=PyPI&logo=pypi&color=23679C
   :width: 110px
   :height: 22px
   :alt: PyPI version
   :target: https://pypi.org/project/tradetide/

.. |mps-downloads| image:: https://img.shields.io/badge/dynamic/xml?url=https%3A%2F%2Fpepy.tech%2Fbadge%2Ftradetide&query=%28%2F%2F%2A%5Blocal-name%28%29%3D%27text%27%5D%29%5Blast%28%29%5D%2Ftext%28%29&style=flat&labelColor=282D35&logoColor=white&label=Total+downloads&logo=simpleanalytics&color=23679C
   :width: 165px
   :height: 22px
   :alt: Total PyPI downloads
   :target: https://pepy.tech/projects/tradetide

.. |mps-pypi-release| image:: https://img.shields.io/badge/dynamic/xml?url=https%3A%2F%2Fpypi.org%2Frss%2Fproject%2Ftradetide%2Freleases.xml&query=substring%28%2Frss%2Fchannel%2Fitem%5B1%5D%2FpubDate%2C+6%2C+11%29&style=flat&labelColor=282D35&logoColor=white&label=Released&logo=pypi&color=23679C
   :width: 167px
   :height: 22px
   :alt: Latest PyPI release date
   :target: https://pypi.org/project/tradetide/#history

.. |mps-docs| image:: https://img.shields.io/github/actions/workflow/status/MartinPdeS/TradeTide/deploy_documentation.yml?style=flat&labelColor=282D35&logoColor=white&label=Docs&logo=readthedocs
   :height: 22px
   :alt: Documentation
   :target: https://martinpdes.github.io/TradeTide/

.. |mps-ci| image:: https://img.shields.io/github/actions/workflow/status/MartinPdeS/TradeTide/tests.yml?style=flat&labelColor=282D35&logoColor=white&label=Tests&logo=githubactions
   :height: 22px
   :alt: Tests
   :target: https://github.com/MartinPdeS/TradeTide/actions/workflows/tests.yml

.. |mps-coverage| image:: https://img.shields.io/badge/dynamic/xml?url=https%3A%2F%2Fraw.githubusercontent.com%2FMartinPdeS%2FTradeTide%2Fpython-coverage-comment-action-data%2Fbadge.svg&query=%28%2F%2F%2A%5Blocal-name%28%29%3D%27text%27%5D%29%5Blast%28%29%5D%2Ftext%28%29&style=flat&labelColor=282D35&logoColor=white&label=Coverage&logo=codecov&color=505E70
   :height: 22px
   :alt: Test coverage
   :target: https://htmlpreview.github.io/?https://github.com/MartinPdeS/TradeTide/blob/python-coverage-comment-action-data/htmlcov/index.html

.. |mps-conda| image:: https://img.shields.io/conda/vn/martinpdes/tradetide?style=flat&labelColor=282D35&logoColor=white&label=Conda&logo=anaconda&color=286A50
   :width: 110px
   :height: 22px
   :alt: Conda version
   :target: https://anaconda.org/martinpdes/tradetide

.. |mps-conda-downloads| image:: https://img.shields.io/conda/dn/martinpdes/tradetide?style=flat&labelColor=282D35&logoColor=white&label=Total+downloads&logo=simpleanalytics&color=286A50
   :width: 165px
   :height: 22px
   :alt: Total Conda downloads
   :target: https://anaconda.org/martinpdes/tradetide

.. |mps-conda-release| image:: https://img.shields.io/badge/dynamic/xml?url=https%3A%2F%2Fanaconda.org%2Fmartinpdes%2Ftradetide%2Fbadges%2Flatest_release_date.svg&query=%28%2F%2F%2A%5Blocal-name%28%29%3D%27text%27%5D%29%5Blast%28%29%5D%2Ftext%28%29&style=flat&labelColor=282D35&logoColor=white&label=Released&logo=anaconda&color=286A50
   :width: 167px
   :height: 22px
   :alt: Latest Conda release date
   :target: https://anaconda.org/martinpdes/tradetide
