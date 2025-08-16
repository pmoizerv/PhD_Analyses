#!/usr/bin/Rscript

# This script is used to download raster data from the locations of interest

# Load the relevant libraries
require("tidyverse")
require("sf")
require("giscoR") # importing country shapefile.
require("terra") # will help us use the raster format.
require("marmap") # topographic color palette
require("elevatr") # search of raster elevation data.
require("ggplot2")
require("raster")
require("rgeoboundaries")

# Extract country polygons
sf_linum_dis = gisco_get_countries(country = c('Spain', 'Portugal', 'Morocco', 'Algeria'), resolution="03")

# Reduce to the relevant locations
sf_linum_red = st_crop(sf_linum_dis, xmin = -10, xmax = 2, ymin = 35, ymax = 40)

# Get elevation data set as raster
elevation_data = get_elev_raster(locations = sf_linum_red, z = 6, clip = "locations")

# Convert raster to data frame
elevation_data = as.data.frame(elevation_data, xy = TRUE)
colnames(elevation_data)[3] <- "elevation"

# remove rows of data frame with one or more NA's, using 'complete.cases'
elevation_data = elevation_data[complete.cases(elevation_data), ]

write.table(elevation_data, "elevation_data_df_map_lten_ltri_pops.txt", col.names=T, row.names=F, quote=F)
