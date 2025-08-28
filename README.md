# 💻 DevOps Test
## Introdução
Este repositório possui arquivos usados para criar uma infraestrutura usando Terraform e AWS EKS e monitora-lo utilizando Grafana.
Pastas:
- `app` - Aplicativo feito com Flask/Python utilizando Docker e para ser hospedado em nosso EKS.
- `infra` - Código Terraform utilizado para criar nossa infraestrutura.
- `docs` - Local aonde salvamos a documentação, screenshorts e logs.

## Passo a Passo
### Criando EKS com Terraform
Como eu já possuia `terraform` instalado e o acesso ao AWS CLI configurado na minha máquina comecei criando modulos para dividir a estrutura, minha ideia de estrutura seria a seguinte:
```bash
Projetos/ilia-test-devops/infra …
➜ tree
.
├── main.tf
└── modules
    ├── cluster
    ├── network
    └── worknodes
```

- Cluster ira armazenar as resources principais do EKS, como aws_eks_cluster.
- Network ira armazenar os resources mais voltados a rede como nossa PVC e subnets.
- Worknodes ira armazenar nossas configurações de nodes, quantos nodes queremos e etc.

Depois de configurado utilizaremos o main.tf para chamar os modulos e as configuração do provider.
Como backend para salvar o state da nossa estrutura irei utilizar o S3.
No main.tf podemos também definir a quantidade desejada de nodes.

Rodando o `terraform plan` e depois `terraform apply` como visto [aqui](docs/logs/terraform_apply_result.log) construimos o nosso ambiente na AWS.

Para acessarmos o nosso cluster, atualizamos nosso kubeconfig:
`aws eks update-kubeconfig --region us-east-1 --name devopstest-production --profile default` e rodamos `k get all`.

Observações finais:
- Enfrentei um erro de permissão ao tentar executar comandos do kubectl, descobri que era necessário inserir um access entry, você pode ve-lo [na linha 24](infra/modules/cluster/main.tf).
- Acredito que estrutura pode melhorar, por exemplo quando precisarmos trabalhar com 2 ambientes (staging e produção por exemplo), por hoje seguirei desse modo.

# Instalando Grafana
Utilizei a linha de comando para instalar o Grafana no nosso ambiente. Com o kubectl já configurado optei por utilizar o helm chart que inclui stack completa de prometheus, alert manager e grafrana: https://artifacthub.io/packages/helm/prometheus-community/kube-prometheus-stack

```bash
# Adicionei o repo do helm
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
# Criando o namespace primeiro
k create ns monitoring
# Instalando o helm
helm install prometheus prometheus-community/kube-prometheus-stack \
  --namespace monitoring
```

Após executa-lo podemos ver o pods subindo: 
```bash
Projetos/ilia-test-devops/infra …
➜ k get pods -A
NAMESPACE     NAME                                                     READY   STATUS      RESTARTS   AGE
kube-system   aws-node-6rnfh                                           2/2     Running     0          19m
kube-system   aws-node-7glz6                                           2/2     Running     0          19m
kube-system   aws-node-crftk                                           2/2     Running     0          38s
kube-system   aws-node-fn79w                                           2/2     Running     0          19m
kube-system   aws-node-jx465                                           2/2     Running     0          19m
kube-system   aws-node-r6vzp                                           2/2     Running     0          39s
kube-system   aws-node-z5w9b                                           2/2     Running     0          19m
kube-system   aws-node-zxxdp                                           2/2     Running     0          19m
kube-system   coredns-6b9575c64c-brg52                                 1/1     Running     0          24m
kube-system   coredns-6b9575c64c-qcbr9                                 1/1     Running     0          24m
kube-system   kube-proxy-5pzk9                                         1/1     Running     0          19m
kube-system   kube-proxy-9zcd7                                         1/1     Running     0          19m
kube-system   kube-proxy-bcqqp                                         1/1     Running     0          19m
kube-system   kube-proxy-hjwvl                                         1/1     Running     0          39s
kube-system   kube-proxy-knwlh                                         1/1     Running     0          38s
kube-system   kube-proxy-qbx8f                                         1/1     Running     0          19m
kube-system   kube-proxy-rw7s5                                         1/1     Running     0          19m
kube-system   kube-proxy-s2dw6                                         1/1     Running     0          19m
monitoring    alertmanager-prometheus-kube-prometheus-alertmanager-0   2/2     Running     0          15m
monitoring    prometheus-grafana-5d8f8df89f-dnmc8                      3/3     Running     0          15m
monitoring    prometheus-kube-prometheus-admission-patch-s59ql         0/1     Completed   0          15m
monitoring    prometheus-kube-prometheus-operator-9945dc645-xjfvq      1/1     Running     0          15m
monitoring    prometheus-kube-state-metrics-75dff79b9f-b97dj           1/1     Running     0          15m
monitoring    prometheus-prometheus-kube-prometheus-prometheus-0       2/2     Running     0          15m
monitoring    prometheus-prometheus-node-exporter-5qcsb                1/1     Running     0          15m
monitoring    prometheus-prometheus-node-exporter-6vk7m                1/1     Running     0          15m
monitoring    prometheus-prometheus-node-exporter-9765k                1/1     Running     0          15m
monitoring    prometheus-prometheus-node-exporter-fck9p                1/1     Running     0          38s
monitoring    prometheus-prometheus-node-exporter-fnhpg                1/1     Running     0          15m
monitoring    prometheus-prometheus-node-exporter-hmfn2                1/1     Running     0          15m
monitoring    prometheus-prometheus-node-exporter-s5kbt                1/1     Running     0          15m
monitoring    prometheus-prometheus-node-exporter-ss5jp                1/1     Running     0          39s

Projetos/ilia-test-devops/infra …
➜ k get svc -n monitoring
NAME                                      TYPE        CLUSTER-IP       EXTERNAL-IP   PORT(S)                      AGE
alertmanager-operated                     ClusterIP   None             <none>        9093/TCP,9094/TCP,9094/UDP   15m
prometheus-grafana                        ClusterIP   172.20.142.207   <none>        80/TCP                       16m
prometheus-kube-prometheus-alertmanager   ClusterIP   172.20.29.48     <none>        9093/TCP,8080/TCP            16m
prometheus-kube-prometheus-operator       ClusterIP   172.20.33.81     <none>        443/TCP                      16m
prometheus-kube-prometheus-prometheus     ClusterIP   172.20.117.196   <none>        9090/TCP,8080/TCP            16m
prometheus-kube-state-metrics             ClusterIP   172.20.223.185   <none>        8080/TCP                     16m
prometheus-operated                       ClusterIP   None             <none>        9090/TCP                     15m
prometheus-prometheus-node-exporter       ClusterIP   172.20.11.183    <none>        9100/TCP                     16m
```

Para acessar o Grafana de modo rapido resolvi editar o service de ClusterIP para LoadBalancer e pegar a senha utilizando `kubectl get secret --namespace monitoring prometheus-grafana -o jsonpath="{.data.admin-password}" | base64 --decode ; echo` e logo era possível acessa-lo diretamente pelo endereço:
![Grafana Panel](docs/imgs/2.png)

Como primeiro dashboard resolvi importar o dashboard de número 15760 (https://grafana.com/grafana/dashboards/15760-kubernetes-views-pods/), acredito que ele dá uma visão muito boa dos pods:
![alt text](docs/imgs/3.png)

Observações finais:
- Claramente simplesmente mudar o service do Grafana para LoadBalancer não é o melhor metodo, se formos usar algo assim em produção devemos verificar a questões de acessos (security group e etc.)
- Seria ideal criar um PersistentVolumeClaim para mantermos os dados mesmo após os pods serem finalizados, como é apenas um teste irei manter desse jeito.

# Criando dados e importando para o Grafana
Utilizando um arquivop de [exemplo da dados](docs/logs/mock_data.json) armazenado no S3 no formato JSON, resolvei usar o Terraform para criar um database e table no AWS Glue para que possamos consumi-lo pelo Athena:
```bash
Projetos/ilia-test-devops/infra via app …
➜ tree             
.
├── main.tf
└── modules
    ├── cluster
    ├── database
    │   ├── main.tf
    │   └── variables.tf
    ├── network
    └── worknodes
```
Com o `terraform apply` executado com sucesso e os resources criados, iremos voltar para o painel do Grafana e instalar o plugin do Athena:
![alt text](docs/imgs/4.png)

E logo após criarmos o datasource da nossa tabela:
![alt text](docs/imgs/6.png)

Com isso conseguimos utilizar os dados dentro de um dashboard:
![alt text](docs/imgs/7.png)
Exemplo da media dos valores:
![alt text](docs/imgs/8.png)
Monitoração dos recursos:
![alt text](docs/imgs/9.png)

Observações finais:
- Os dados que utilizei foram muitos simples podia ter utilizado timestamps, por exemplo.

# Aplicação para monitorarmos
Criei uma aplicação bem simples que retornar a quantidade de pedros que tem dentro de um time, adicionei uma condicional que se a quantidade for maior que 9 ele ira retornar 500 ao invés de 200, minha intenção é utilizar isso no monitoramento para que tenhamos dados diferentes.
![alt text](docs/imgs/12.png)

Por enquanto criei um simples [yaml file](app/deployment.yaml) para executar o deploy dentro do nosso cluster.
Gerei a imagem localmente e envie para o meu ECR:
![alt text](docs/imgs/13.png)
E executei `k apply -f deployment.yaml`
```bash

Projetos/ilia-test-devops/app on 🐳 v28.3.2 …
➜ k apply -f deployment.yaml -n app
deployment.apps/devopstest-app created
service/devopstest-app-lb-svc created

Projetos/ilia-test-devops/app took 2.2s …
➜ k get pods -A
NAMESPACE     NAME                                                     READY   STATUS    RESTARTS   AGE
app           devopstest-app-6d57fd75d-4sf4c                           1/1     Running   0          4s
app           devopstest-app-6d57fd75d-nnnpb                           0/1     Pending   0          4s
app           devopstest-app-6d57fd75d-s9v7m                           0/1     Pending   0          4s
kube-system   aws-node-6rnfh                                           2/2     Running   0          3h7m
kube-system   aws-node-7glz6                                           2/2     Running   0          3h7m
kube-system   aws-node-crftk                                           2/2     Running   0          168m
kube-system   aws-node-fn79w                                           2/2     Running   0          3h7m
kube-system   aws-node-jx465                                           2/2     Running   0          3h7m
kube-system   aws-node-r6vzp                                           2/2     Running   0          168m
kube-system   aws-node-z5w9b                                           2/2     Running   0          3h7m
kube-system   aws-node-zxxdp                                           2/2     Running   0          3h7m
kube-system   coredns-6b9575c64c-brg52                                 1/1     Running   0          3h12m
kube-system   coredns-6b9575c64c-qcbr9                                 1/1     Running   0          3h12m
kube-system   kube-proxy-5pzk9                                         1/1     Running   0          3h7m
kube-system   kube-proxy-9zcd7                                         1/1     Running   0          3h7m
kube-system   kube-proxy-bcqqp                                         1/1     Running   0          3h7m
kube-system   kube-proxy-hjwvl                                         1/1     Running   0          168m
kube-system   kube-proxy-knwlh                                         1/1     Running   0          168m
kube-system   kube-proxy-qbx8f                                         1/1     Running   0          3h7m
kube-system   kube-proxy-rw7s5                                         1/1     Running   0          3h7m
kube-system   kube-proxy-s2dw6                                         1/1     Running   0          3h7m
monitoring    alertmanager-prometheus-kube-prometheus-alertmanager-0   2/2     Running   0          3h3m
monitoring    prometheus-grafana-5d8f8df89f-dnmc8                      3/3     Running   0          3h3m
monitoring    prometheus-kube-prometheus-operator-9945dc645-xjfvq      1/1     Running   0          3h3m
monitoring    prometheus-kube-state-metrics-75dff79b9f-b97dj           1/1     Running   0          3h3m
monitoring    prometheus-prometheus-kube-prometheus-prometheus-0       2/2     Running   0          3h3m
monitoring    prometheus-prometheus-node-exporter-5qcsb                1/1     Running   0          3h3m
monitoring    prometheus-prometheus-node-exporter-6vk7m                1/1     Running   0          3h3m
monitoring    prometheus-prometheus-node-exporter-9765k                1/1     Running   0          3h3m
monitoring    prometheus-prometheus-node-exporter-fck9p                1/1     Running   0          168m
monitoring    prometheus-prometheus-node-exporter-fnhpg                1/1     Running   0          3h3m
monitoring    prometheus-prometheus-node-exporter-hmfn2                1/1     Running   0          3h3m
monitoring    prometheus-prometheus-node-exporter-s5kbt                1/1     Running   0          3h3m
monitoring    prometheus-prometheus-node-exporter-ss5jp                1/1     Running   0          168m

Projetos/ilia-test-devops/app …
➜ k get pods -A
NAMESPACE     NAME                                                     READY   STATUS    RESTARTS   AGE
app           devopstest-app-6d57fd75d-4sf4c                           1/1     Running   0          10s
app           devopstest-app-6d57fd75d-nnnpb                           0/1     Pending   0          10s
app           devopstest-app-6d57fd75d-s9v7m                           0/1     Pending   0          10s
kube-system   aws-node-6rnfh                                           2/2     Running   0          3h7m
kube-system   aws-node-7glz6                                           2/2     Running   0          3h7m
kube-system   aws-node-crftk                                           2/2     Running   0          168m
kube-system   aws-node-fn79w                                           2/2     Running   0          3h7m
kube-system   aws-node-jx465                                           2/2     Running   0          3h7m
kube-system   aws-node-r6vzp                                           2/2     Running   0          168m
kube-system   aws-node-z5w9b                                           2/2     Running   0          3h7m
kube-system   aws-node-zxxdp                                           2/2     Running   0          3h7m
kube-system   coredns-6b9575c64c-brg52                                 1/1     Running   0          3h12m
kube-system   coredns-6b9575c64c-qcbr9                                 1/1     Running   0          3h12m
kube-system   kube-proxy-5pzk9                                         1/1     Running   0          3h7m
kube-system   kube-proxy-9zcd7                                         1/1     Running   0          3h7m
kube-system   kube-proxy-bcqqp                                         1/1     Running   0          3h7m
kube-system   kube-proxy-hjwvl                                         1/1     Running   0          168m
kube-system   kube-proxy-knwlh                                         1/1     Running   0          168m
kube-system   kube-proxy-qbx8f                                         1/1     Running   0          3h7m
kube-system   kube-proxy-rw7s5                                         1/1     Running   0          3h7m
kube-system   kube-proxy-s2dw6                                         1/1     Running   0          3h7m
monitoring    alertmanager-prometheus-kube-prometheus-alertmanager-0   2/2     Running   0          3h3m
monitoring    prometheus-grafana-5d8f8df89f-dnmc8                      3/3     Running   0          3h3m
monitoring    prometheus-kube-prometheus-operator-9945dc645-xjfvq      1/1     Running   0          3h3m
monitoring    prometheus-kube-state-metrics-75dff79b9f-b97dj           1/1     Running   0          3h3m
monitoring    prometheus-prometheus-kube-prometheus-prometheus-0       2/2     Running   0          3h3m
monitoring    prometheus-prometheus-node-exporter-5qcsb                1/1     Running   0          3h3m
monitoring    prometheus-prometheus-node-exporter-6vk7m                1/1     Running   0          3h3m
monitoring    prometheus-prometheus-node-exporter-9765k                1/1     Running   0          3h3m
monitoring    prometheus-prometheus-node-exporter-fck9p                1/1     Running   0          168m
monitoring    prometheus-prometheus-node-exporter-fnhpg                1/1     Running   0          3h3m
monitoring    prometheus-prometheus-node-exporter-hmfn2                1/1     Running   0          3h3m
monitoring    prometheus-prometheus-node-exporter-s5kbt                1/1     Running   0          3h3m
monitoring    prometheus-prometheus-node-exporter-ss5jp                1/1     Running   0          168m

Projetos/ilia-test-devops/app …
➜ k get svc -A
NAMESPACE     NAME                                                 TYPE           CLUSTER-IP       EXTERNAL-IP                                                              PORT(S)                        AGE
app           devopstest-app-lb-svc                                LoadBalancer   172.20.207.25    a556c2e57004241abbb35b125801869a-943777168.us-east-1.elb.amazonaws.com   80:30317/TCP                   16s
default       kubernetes                                           ClusterIP      172.20.0.1       <none>                                                                   443/TCP                        3h14m
kube-system   eks-extension-metrics-api                            ClusterIP      172.20.195.15    <none>                                                                   443/TCP                        3h14m
kube-system   kube-dns                                             ClusterIP      172.20.0.10      <none>                                                                   53/UDP,53/TCP,9153/TCP         3h12m
kube-system   prometheus-kube-prometheus-coredns                   ClusterIP      None             <none>                                                                   9153/TCP                       3h3m
kube-system   prometheus-kube-prometheus-kube-controller-manager   ClusterIP      None             <none>                                                                   10257/TCP                      3h3m
kube-system   prometheus-kube-prometheus-kube-etcd                 ClusterIP      None             <none>                                                                   2381/TCP                       3h3m
kube-system   prometheus-kube-prometheus-kube-proxy                ClusterIP      None             <none>                                                                   10249/TCP                      3h3m
kube-system   prometheus-kube-prometheus-kube-scheduler            ClusterIP      None             <none>                                                                   10259/TCP                      3h3m
kube-system   prometheus-kube-prometheus-kubelet                   ClusterIP      None             <none>                                                                   10250/TCP,10255/TCP,4194/TCP   3h3m
monitoring    alertmanager-operated                                ClusterIP      None             <none>                                                                   9093/TCP,9094/TCP,9094/UDP     3h3m
monitoring    prometheus-grafana                                   LoadBalancer   172.20.142.207   a9de32ffb497241e69d8c24a3a04c1ce-293031891.us-east-1.elb.amazonaws.com   80:30739/TCP                   3h3m
monitoring    prometheus-kube-prometheus-alertmanager              ClusterIP      172.20.29.48     <none>                                                                   9093/TCP,8080/TCP              3h3m
monitoring    prometheus-kube-prometheus-operator                  ClusterIP      172.20.33.81     <none>                                                                   443/TCP                        3h3m
monitoring    prometheus-kube-prometheus-prometheus                ClusterIP      172.20.117.196   <none>                                                                   9090/TCP,8080/TCP              3h3m
monitoring    prometheus-kube-state-metrics                        ClusterIP      172.20.223.185   <none>                                                                   8080/TCP                       3h3m
monitoring    prometheus-operated                                  ClusterIP      None             <none>                                                                   9090/TCP                       3h3m
monitoring    prometheus-prometheus-node-exporter                  ClusterIP      172.20.11.183    <none>                                                                   9100/TCP                       3h3m

```
Com isso conseguimos acessar a aplicação via o endereço `a556c2e57004241abbb35b125801869a-943777168.us-east-1.elb.amazonaws.com`.

E podemos monitora-lo no Grafana:
![alt text](docs/imgs/11.png)

⚠️ Eu não implementei o Github Actions.

## Bibliografia
Segue os links dos sites que utilizei para me ajudar nesse desafio:
- https://blog.impulso.team/como-criar-e-gerenciar-ambientes-eks-com-terraform-na-aws-ctbp/
- https://registry.terraform.io/providers/hashicorp/aws/latest/docs
- https://grafana.com/docs/grafana/latest/setup-grafana/installation/helm/
- https://github.com/awslabs/amazon-timestream-tools/blob/mainline/sample_apps/python/live_analytics/basic_example/CrudAndSimpleIngestionExample.py
- https://stackoverflow.com/questions/72819463/no-cluster-found-for-name-mvp-eks#comment128620463_72819463
- https://repost.aws/knowledge-center/eks-api-recover-cluster-access
- https://mantalus.com/blog/prometheus-and-grafana-on-amazon-eks/
- https://medium.com/@prasad.midde3/monitoring-kubernetes-with-prometheus-and-grafana-on-amazon-eks-18f2371f2597
- https://medium.com/@abubakr.sadiq/integrating-prometheus-and-grafana-with-a-running-eks-cluster-a-step-by-step-guide-98a0d094fd85
- https://medium.com/@devopsrockers/deployment-of-prometheus-and-grafana-using-helm-in-eks-cluster-fb12e1ba3458