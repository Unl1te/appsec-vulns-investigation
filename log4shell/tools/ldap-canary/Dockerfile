FROM python:3.12-alpine
WORKDIR /srv
COPY ldap_canary.py /srv/ldap_canary.py
RUN mkdir -p /events
EXPOSE 1389
CMD ["python", "-u", "/srv/ldap_canary.py"]
