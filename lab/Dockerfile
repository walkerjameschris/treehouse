FROM quay.io/jupyter/minimal-notebook
COPY --from=ghcr.io/astral-sh/uv /uv /uvx /bin/
RUN pip install nb_venv_kernels
USER root
RUN apt-get update && apt-get install -y fonts-jetbrains-mono
COPY overrides.json /opt/conda/share/jupyter/lab/settings/overrides.json
USER jovyan
