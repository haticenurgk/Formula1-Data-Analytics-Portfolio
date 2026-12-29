# Formula 1 Data Analytics Portfolio

An end-to-end data analytics project exploring Formula 1 World Championship data from 1950 to 2024 using SQL Server and R. The project combines relational data modeling, data quality checks, exploratory analysis, statistical summaries, and visual storytelling.

## Project scope

- Relational database design and SQL analysis (12 analysis scripts are maintained separately and should be added to `sql/data_analysis/`).
- Data cleaning and transformation with `tidyverse`.
- Joining race results with drivers, constructors, circuits, races, and status descriptions.
- Exploratory analysis of driver wins, constructor performance, race outcomes, reliability, and grid-versus-finish position.
- Visualizations with base R and `ggplot2`.

## Data

The `data/raw/` directory contains 14 CSV tables: circuits, constructors, constructor results, constructor standings, drivers, driver standings, lap times, pit stops, qualifying, races, results, seasons, sprint results, and status. The dataset includes historical Formula 1 records through the 2024 season.

## Repository structure

```text
Formula1_Data_Analytics_Portfolio/
├── data/raw/              # Source CSV files
├── sql/                   # SQL Server scripts (add the 12 local .sql files)
├── r/                     # R analysis script
├── visualizations/        # Exported plots
├── documentation/         # Academic project report
├── presentations/         # Project presentations
└── Formula1_Data_Analytics.Rproj
```

## Getting started

1. Install R and RStudio.
2. Install the required package: `install.packages("tidyverse")`.
3. Open `Formula1_Data_Analytics.Rproj` in RStudio.
4. Run `r/f1_data_analysis.R`.
5. The script reads source files from `data/raw/` and exports selected plots to the project working directory.

## Main analysis questions

1. Which drivers recorded the most Grand Prix wins between 1950 and 2024?
2. How did the performance of Red Bull, Mercedes, Ferrari, and McLaren change from 2020 to 2024?
3. How did race completion and mechanical reliability evolve across Formula 1 history?
4. What relationship exists between starting grid position and finishing position?

## Tools and methods

- Microsoft SQL Server / T-SQL
- R and RStudio
- `tidyverse`, `dplyr`, `tidyr`, `stringr`, `ggplot2`, `readr`
- Data cleaning, joins, aggregation, missing-value analysis, correlation, and visualization

## Notes

This repository is a portfolio adaptation of an academic project. The supplied SQL scripts were not included in the uploaded archive; add the 12 `.sql` files from the local `SQL/Data_Analysis` folder before publishing the complete SQL component. Review the report and slides for any institution-specific details you do not want to make public.

## Data source and attribution

Add the original dataset source URL and its license/attribution here before making the repository public. Confirm that redistribution of the CSV files is permitted by the dataset provider.
