#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Created on Mon Jun 23 15:51:15 2025

@author: capsella

DFE inference & plotting script with alpha and configurable fixed parameters
- Reads a JSON config, mapping each population to its parametrization and optional fixed_params
- Plots multi-population DFE bar plot and alpha bar plot
- The .csv files are processed SFS files with two columns: 'neutral' and 'selected', to match the fastDFE style
- Run: python3 run_and_plot_dfe.py --config config.json pop1-40.csv pop2-50.csv pop3-26.csv ...

Example config.json:
{
  "pop_1": {
    "parametrization": "GammaExpParametrization",
    "fixed_params": { "all": { "eps": 0 } }
  },
  "pop_2": {
    "parametrization": "DiscreteParametrization"
  },
  ...
  "pop_3": {
    "parametrization": "GammaDiscreteParametrization",
    "fixed_params": { "all": { "S_b": 1, "p_b": 0.2 } }
  }
}
"""
import os
import json
import argparse
import numpy as np
import matplotlib.pyplot as plt
import fastdfe as fd

# Fixed populations and colors
POPULATIONS = [
    "pop1", "pop2", "pop3", "pop4",
    "pop5", "pop6", "pop7",
    "pop8", "pop9", "pop10",
    "pop11", "pop12"
]
COLORS = [
    "#440154", "#482173", "#433E85", "#1B5189",
    "#A9FFBD", "#A9D9BD", "#8CC483", "#7EBA80",
    "#4E9E63", "#468C3A", "#0E5F2F", "#143A0C"
]

# Discretization intervals & categories. Rescaled to Ne*S, because fastdfe output is in 4*Ne*S
#INTERVALS = np.array([-np.inf, -25, -2.5, -0.25, 0, 0.25, np.inf])
#CATEGORIES = ["<-100", "-100 to -10", "-10 to -1", "-1 to 0", "0 to 1", ">1"]

#INTERVALS = np.array([-np.inf, -25, -0.25, 0, 0.25, np.inf])
#CATEGORIES = ["<-100", "-100 to -1", "-1 to 0", "0 to 1", ">1"]

INTERVALS = np.array([-np.inf, -25, -0.25, 0.25, np.inf])
CATEGORIES = ["<-100", "-100 to -1", "-1 to 1", ">1"]

# Output files
DFE_PLOT_FILE = "population_dfe_barplot.pdf"
ALPHA_PLOT_FILE = "population_alpha_barplot.pdf"
GROUPED_DFE_PLOT_FILE = "grouped_dfe_barplot.pdf"
GROUPED_ALPHA_PLOT_FILE = "grouped_alpha_boxplot.pdf"

# Map config strings to fastdfe parametrization classes
PARAM_MAP = {
    "GammaExpParametrization": fd.GammaExpParametrization,
    "DiscreteParametrization": fd.DiscreteParametrization,
    "GammaDiscreteParametrization": fd.GammaDiscreteParametrization,
    "DisplacedGammaParametrization": fd.DisplacedGammaParametrization,
    "DiscreteFractionalParametrization": fd.DiscreteFractionalParametrization
}

def plot_multi_population_barplot(dfe_list, dfe_errors, pops, colors):
    bar_width = 0.6 / len(pops)
    x = np.arange(len(CATEGORIES))
    plt.figure(figsize=(12, 6))
    for i, (dfe, err, pop, col) in enumerate(zip(dfe_list, dfe_errors, pops, colors)):
        plt.bar(x + i * bar_width, dfe, width=bar_width,
                label=pop, yerr=err, capsize=3, color=col)
    plt.xticks(x + bar_width*(len(pops)-1)/2, CATEGORIES)
    plt.xlabel("DFE Interval")
    plt.ylabel("Density")
    plt.legend(ncol=2, bbox_to_anchor=(1.02, 1), loc='upper left')
    plt.tight_layout()
    plt.savefig(DFE_PLOT_FILE)
    plt.close()
    print(f"Saved DFE plot to {DFE_PLOT_FILE}")


def plot_alpha_barplot(alpha_vals, pops, colors):
    x = np.arange(len(pops))
    plt.figure(figsize=(12, 6))
    plt.bar(x, alpha_vals, color=colors)
    plt.xticks(x, pops, rotation=45, ha='right')
    plt.ylabel("α (Alpha)")
    plt.title("Inferred α per Population")
    plt.tight_layout()
    plt.savefig(ALPHA_PLOT_FILE)
    plt.close()
    print(f"Saved alpha plot to {ALPHA_PLOT_FILE}")

def plot_grouped_dfe_barplot(dfe_list, dfe_errors, pops, colors):
    group1 =  ["pop1", "pop2", "pop3", "pop4"]
    group2 = ["pop5", "pop6", "pop7",
     "pop8", "pop9", "pop10",
     "pop11", "pop12"]

    def group_stats(group):
        idxs = [pops.index(p) for p in group]
        dfe_arr = np.array([dfe_list[i] for i in idxs])
        mean = dfe_arr.mean(axis=0)
        stderr = dfe_arr.std(axis=0) / np.sqrt(len(group))
        return mean, stderr

    mean1, err1 = group_stats(group1)
    mean2, err2 = group_stats(group2)

    x = np.arange(len(CATEGORIES))
    bar_width = 0.35
    plt.figure(figsize=(10, 5))
    plt.bar(x - bar_width / 2, mean1, yerr=err1, capsize=4,
            width=bar_width, label='Outcrossers', color='#440154')
    plt.bar(x + bar_width / 2, mean2, yerr=err2, capsize=4,
            width=bar_width, label='Selfers', color='#143A0C')

    plt.xticks(x, CATEGORIES)
    plt.xlabel("DFE Interval")
    plt.ylabel("Average Density")
    plt.title("Grouped DFE (Outcrossers vs. Selfers)")
    plt.legend()
    plt.tight_layout()
    plt.savefig(GROUPED_DFE_PLOT_FILE)
    plt.close()
    print(f"Saved grouped DFE plot to {GROUPED_DFE_PLOT_FILE}")
    
def plot_grouped_alpha_boxplot(alpha_list, pops):
    group1 = ["pop1", "pop2", "pop3", "pop4"]
    group2 = [ "pop5", "pop6", "pop7",
     "pop8", "pop9", "pop10",
     "pop11", "pop12"]

    def get_group_alphas(group):
        idxs = [pops.index(p) for p in group]
        return [alpha_list[i] for i in idxs]

    alphas1 = get_group_alphas(group1)
    alphas2 = get_group_alphas(group2)

    fig, ax = plt.subplots(figsize=(6, 5))
    box = ax.boxplot([alphas1, alphas2], patch_artist=True, widths=0.5,
                     labels=["Outcrossers", "Selfers"])

    # Set custom colors
    colors = ["#440154", "#143A0C"]
    for patch, color in zip(box['boxes'], colors):
        patch.set_facecolor(color)
        patch.set_edgecolor('black')
    for whisker in box['whiskers']:
        whisker.set_color('black')
    for cap in box['caps']:
        cap.set_color('black')
    for median in box['medians']:
        median.set_color('yellow')

    ax.set_ylabel("α (Alpha)")
    ax.set_title("Alpha Distributions by Group")
    plt.tight_layout()
    plt.savefig(GROUPED_ALPHA_PLOT_FILE)
    plt.close()
    print(f"Saved grouped alpha boxplot to {GROUPED_ALPHA_PLOT_FILE}")


def main(sfs_files, config_path):
    # Load parametrization config
    with open(config_path) as cf:
        config = json.load(cf)

    # Match files to populations in order
    pop_files = []
    for pop in POPULATIONS:
        matches = [f for f in sfs_files if os.path.basename(f).startswith(pop + "-")]
        if not matches:
            raise FileNotFoundError(f"No SFS file found for population '{pop}'")
        pop_files.append(matches[0])

    dfe_list, dfe_errors, alpha_list = [], [], []

    for pop, fpath in zip(POPULATIONS, pop_files):
        print(f"Processing {pop} -> {fpath}")
        # Load spectra
        sfs_full = fd.Spectra.from_file(fpath)
        sfs_neut = sfs_full.select('neutral')
        sfs_sel = sfs_full.select('selected')

        # Read parametrization and fixed_params
        pop_cfg = config.get(pop)
        if not pop_cfg or 'parametrization' not in pop_cfg:
            raise ValueError(f"Config for {pop} must include 'parametrization'.")
        param_name = pop_cfg['parametrization']
        if param_name not in PARAM_MAP:
            raise ValueError(f"Unknown parametrization '{param_name}' for {pop}")
        model = PARAM_MAP[param_name]()
        fixed_params = pop_cfg.get('fixed_params', {})

        # Run inference
        inf = fd.BaseInference(
            sfs_neut, sfs_sel,
            n_runs=100,
            model=model,
            do_bootstrap=True,
            n_bootstraps=1000,
            n_bootstrap_retries=5,
            fixed_params=fixed_params
        )
        inf.run()

        # Discretized DFE with CI
        dfe_vals, dfe_ci = inf.get_discretized(intervals=INTERVALS)
        dfe_list.append(dfe_vals)
        dfe_errors.append(dfe_ci)

        # Alpha
        alpha = inf.get_alpha()
        alpha_list.append(alpha)

    # Generate plots
    plot_multi_population_barplot(dfe_list, dfe_errors, POPULATIONS, COLORS)
    plot_alpha_barplot(alpha_list, POPULATIONS, COLORS)
    plot_grouped_alpha_boxplot(alpha_list, POPULATIONS)
    plot_grouped_dfe_barplot(dfe_list, dfe_errors, POPULATIONS, COLORS)
    




if __name__ == '__main__':
    parser = argparse.ArgumentParser(
        description="Plot DFE & alpha for multiple populations using a config file"
    )
    parser.add_argument('--config', required=True,
                        help='JSON file mapping population to parametrization and fixed_params')
    parser.add_argument('sfs_files', nargs='+',
                        help='SFS files (e.g. pop1-40.csv)')
    args = parser.parse_args()
    main(args.sfs_files, args.config)
