#!/usr/bin/env python
# -*- coding: utf-8 -*-

from pathlib import Path

from martinpdes_docs import configure

docs_source = Path(__file__).resolve().parent

globals().update(
    configure(
        project="TradeTide",
        package="TradeTide",
        version="auto",
        author="Martin Poinsinet de Sivry-Houle",
        repository="MartinPdeS/TradeTide",
        logo="../images/logo-light.svg",
        html_theme_options={"logo": {"image_dark": "../images/logo-dark.svg"}},
        favicon="_static/favicon.png",
        prefer_installed_package=True,
        gallery_default_thumb=str(docs_source / "_static" / "icon.png"),
        logo_text="",
        logo_alt_text="TradeTide logo",
        html_css_files=["layout.css"],
    )
)


# -
