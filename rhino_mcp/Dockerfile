FROM python:3.11-slim

WORKDIR /app

COPY pyproject.toml ./
COPY rhino_mcp ./rhino_mcp

RUN pip install --no-cache-dir --upgrade pip setuptools wheel \
    && pip install --no-cache-dir -e .

# host.docker.internal lets the container reach the Rhino socket server
# running on your Windows host (outside the container).
ENV RHINO_MCP_HOST=host.docker.internal
ENV RHINO_MCP_PORT=9876
ENV GH_MCP_PORT=9999

# MCP talks JSON-RPC over stdio - do not print anything else to stdout.
CMD ["python", "-m", "rhino_mcp.server"]
