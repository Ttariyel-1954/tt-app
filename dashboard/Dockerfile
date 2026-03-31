FROM rocker/shiny:4.3
RUN install2.r --error bslib httr jsonlite DT htmltools
COPY app.R /srv/shiny-server/app.R
RUN rm -rf /srv/shiny-server/index.html /srv/shiny-server/sample-apps
EXPOSE 3838
CMD ["/usr/bin/shiny-server"]
