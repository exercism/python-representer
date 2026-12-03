FROM python:3.15.2-alpine3.24

COPY requirements.txt /requirements.txt

RUN apk update && apk upgrade\
 && apk --no-cache add bash\
 && apk cache clean


# Don't write bytecode when Python runs, and don't buffer output.
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1

# Pip compiles each package to bytecode as it installs it, so every run
# starts pytest and its dependencies from compiled files instead of compiling
# them from source first.
RUN --mount=type=cache,target=/root/.cache/pip pip install -r /requirements.txt

COPY . /opt/representer

# Compile the runner to bytecode now, so runs don't compile it. The
# checked-hash files stay valid however the file times change.
RUN python3 -m compileall -q --invalidation-mode=checked-hash /opt/representer/representer /opt/representer/bin

WORKDIR /opt/representer

ENTRYPOINT ["sh","/opt/representer/bin/run.sh"]
