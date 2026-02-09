### Manually add the api key secret

```
kubectl create secret generic datadog-secret --from-literal api-key="<DATADOG_API_KEY>"
```
