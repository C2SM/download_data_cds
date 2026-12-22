#!/bin/bash
# File Name: calc_day_mon.sh
# Author: ruth.lorenz@c2sm.ethz.ch
# Created: 13/01/22
# Modified: Tue 15 Dec 2026 04:24:42 PM CET
# Purpose : calculate monthly means for e.g. derived variables calculated
#           using calc_variable_from_other_variable.py or any other case where
#           monthly calcualtion needs to be done

###-------------------------------------------------------
printf -v date '%(%Y-%m-%d_%H%M%S)T' -1
logfile="calc_mon_era5_v2_$date.log"
{
##-----------------------##
## load required modules ##
##-----------------------##
module load cdo

##---------------------##
## user specifications ##
##-------------------- ##
DATA="era5_cds"
data="era5"
variable="pr"
# aggregation method, depends on variable (mean, sum, max, min)
agg_method="mean"
grid="native"

## years which need to be processed
syear=1940
eyear=1978

archive=/net/atmos/data/${DATA}
version=v2

outdir=${archive}/processed/${version}

# set chunksizes for lat and lon
lat_ck="45"
lon_ck="22"

for VARI in $variable
do
    echo "Processing variable $VARI, with aggregation method $agg_method."
    workdir=${outdir}/work/${VARI}
    ## create directories if do not exist yet
    mkdir -p ${workdir}

    for YEAR in $(seq ${syear} ${eyear})
    do
        echo $YEAR
        mkdir -p ${outdir}/${VARI}/mon/${grid}/${YEAR}

        for MONTH in $(seq -w 01 12)
        do
            echo $MONTH
            name_mon=${outdir}/${VARI}/mon/${grid}/${YEAR}/${VARI}_mon_${data}_${YEAR}${MONTH}.nc
            name_day=${outdir}/${VARI}/day/${grid}/${YEAR}/${VARI}_day_${data}_${YEAR}${MONTH}.nc

            if [[ ${agg_method} = "mean" ]]; then
                cdo -b f64 monmean ${name_day} ${name_mon}
            elif [[ ${agg_method} = "sum" ]]; then
                cdo -b f64 monsum ${name_day} ${name_mon}
            elif [[ ${agg_method} = "max" ]]; then
                cdo -b f64 monmax ${name_day} ${name_mon}
            elif [[ ${agg_method} = "min" ]]; then
                cdo -b f64 monmin ${name_day} ${name_mon}
            fi
        done

        # clean up workdir
        #rm ${workdir}/*
    done

done


} 2>&1 | tee logfiles/${logfile}
