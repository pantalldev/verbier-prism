ARG PRISM
FROM $PRISM
ARG SUGGESTED=yes
COPY petstore.oas3.yaml verbier.json ./
COPY verbier ./verbier
RUN if [ "$SUGGESTED" != yes ]; then rm verbier/suggested.json; fi
EXPOSE 3000
CMD ["mock", "--host", "0.0.0.0", "--port", "3000", "petstore.oas3.yaml"]
