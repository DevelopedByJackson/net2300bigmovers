#!/bin/bash

function get_stocks() {
        echo -e "\nBig Mover Stocks List $(/bin/date "+%Y-%m-%d") (updated at $(/bin/date +"%-I:%M %p %Z"))\n\n----------------------"
stock_json=$(/usr/bin/curl -s "https://gdsapi.cnbc.com/market-mover/groupMover/SP500/CHANGE_PCT/BOTH/12.json")

while IFS=$'\t' read -r name price volume change; do

    echo "Stock: $name"
    echo "Price: \$$price"
    echo "Volume: $volume"
    echo "Change: $change%"
    echo "----------------------"

done < <(
    echo "$stock_json" | /usr/bin/jq -r '
      .rankedSymbolList[]
      | .rankedSymbols[]
      | [.symbolDesc, .symbolData.lastPrice, .symbolData.volume, .symbolData.changePct]
      | @tsv
    '
)
}
output_file="/home/jackson.cole/BigMoverStockTracker/jackson.cole.bigmovers.log"
echo "[$(/bin/date "+%Y-%m-%d %H:%M:%S")] Fetching stock data..."
get_stocks >> "$output_file"
echo "[$(/bin/date "+%Y-%m-%d %H:%M:%S")] Finished! Data saved to $output_file"
