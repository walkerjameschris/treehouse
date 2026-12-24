FROM quay.io/jupyter/minimal-notebook
COPY --from=ghcr.io/astral-sh/uv /uv /uvx /bin/
RUN pip install nb_venv_kernels
RUN curl -fsSL https://pi.dev/install.sh | sh
COPY overrides.json /opt/conda/share/jupyter/lab/settings/overrides.json
USER jovyan
