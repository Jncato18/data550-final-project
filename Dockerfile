# Start with an image with R already installed
FROM rocker/r-ubuntu

# Install required software and system dependencies
RUN apt-get update && apt-get install -y \
    pandoc \
    make \
    curl \
    libuv1-dev \
    libxml2-dev \
    libcurl4-openssl-dev \
    libnode-dev \
    libicu-dev

# Create and set the working directory
RUN mkdir /project
WORKDIR /project

# Create project directories
RUN mkdir code
RUN mkdir data
RUN mkdir output

# Copy relevant project files
COPY code code
COPY data data
COPY Makefile .
COPY NHAMCS_Analysis.Rmd .

# Copy essential renv files
COPY .Rprofile .
COPY renv.lock .
RUN mkdir renv
COPY renv/activate.R renv
COPY renv/settings.json renv

# Restore required R packages
RUN Rscript -e "renv::restore(prompt=FALSE)"

# Create a directory for the final report
RUN mkdir report

# Generate the report and move it to the final report directory
CMD make && mv NHAMCS_Analysis.html report/