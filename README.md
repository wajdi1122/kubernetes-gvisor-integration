# gVisor Container Isolation Lab

## Objectif

Ce laboratoire étudie l'intégration de **gVisor (`runsc`) dans Kubernetes/K3s** afin de renforcer l'isolation des workloads conteneurisés. Il compare l'exécution de conteneurs avec le runtime standard (runc) et gVisor sur plusieurs aspects : visibilité de l'hôte, opérations sensibles, démarrage, CPU, I/O, réseau, mémoire et performances PostgreSQL.

> Les résultats sont issus d'un laboratoire VirtualBox/Vagrant et ne représentent pas des benchmarks universels.

## Architecture

Deux VM Ubuntu 22.04 sont provisionnées avec Vagrant et VirtualBox :

| Machine | Adresse IP | Ressources |
|---|---|---|
| `gvisor-cp` | `192.168.56.10` | 3 CPU, 3 Go RAM |
| `gvisor-worker` | `192.168.56.11` | 2 CPU, 2 Go RAM |

- K3s : `v1.37.2+k3s1`
- gVisor : runtime `runsc`, utilisé sur le worker
- Dossier partagé : `/workspace`
- Runtime de référence : runc
- Runtime étudié : gVisor/runsc

## Structure

```text
.
├── Vagrantfile
├── config/
│   ├── 10-gvisor.toml
│   └── runtimeclass-gvisor.yaml
├── avec-gvisor/
│   ├── manifests/
│   └── resultats/
├── sans-gvisor/
│   ├── manifests/
│   └── resultats/
├── comparaison/
└── tests/
    └── scripts de test
```

## Pré-requis

- Windows 11 (ou hôte compatible Vagrant/VirtualBox)
- Vagrant
- VirtualBox
- Accès réseau pour télécharger la box Ubuntu et les images de conteneurs

## Provisionnement

Depuis le dossier du projet :

```bash
vagrant up
```

Connexion aux VM :

```bash
vagrant ssh gvisor-cp
vagrant ssh gvisor-worker
```

Le Vagrantfile configure le réseau privé, les ressources des VM et le partage de dossier `/workspace`.

## Cluster K3s

Le cluster est composé d'un Control Plane et d'un Worker :

- Control Plane : `gvisor-cp` (`192.168.56.10`)
- Worker : `gvisor-worker` (`192.168.56.11`)

Le Worker est joint au cluster en mode K3s agent. Pour vérifier l'état des nœuds depuis le Control Plane :

```bash
sudo kubectl get nodes -o wide
```

## Installation et intégration gVisor

gVisor est installé sur `gvisor-worker` via le dépôt officiel et le paquet `runsc`. Le runtime est ensuite déclaré dans la configuration containerd de K3s au moyen d'un fragment de configuration.

Configuration présentée dans `config/10-gvisor.toml` :

```toml
[plugins.'io.containerd.cri.v1.runtime'.containerd.runtimes.runsc]
  runtime_type = "io.containerd.runsc.v1"
```

RuntimeClass Kubernetes :

```yaml
# config/runtimeclass-gvisor.yaml
```

Le fichier de configuration containerd généré par K3s ne doit pas être modifié directement : privilégier les mécanismes de configuration complémentaires prévus par K3s.

## Workloads testés

Les manifests sont répartis pour faciliter la comparaison :

- `sans-gvisor/manifests/` : workloads utilisant le runtime standard.
- `avec-gvisor/manifests/` : workloads déclarant `runtimeClassName: gvisor`.

Les workloads incluent des pods de test et PostgreSQL utilisé pour les essais de performances.

## Tests réalisés

| Test | Objectif |
|---|---|
| Test 1 | Vérifier l'environnement noyau apparent et l'accès à `dmesg` |
| Test 2 | Comparer les informations système et les montages visibles depuis le conteneur |
| Test 3 | Observer les processus runtime depuis l'hôte |
| Test 4 | Mesurer le démarrage des Pods (plusieurs essais) |
| Test 5 | Comparer calcul et appels système |
| Test 6a | Mesurer des copies de données avec différentes tailles de blocs |
| Test 6b | Mesurer écriture, lecture et création de petits fichiers dans un volume |
| Test 7 | Mesurer les performances HTTP avec ApacheBench |
| Test 8 | Comparer la mémoire observée depuis Kubernetes et depuis l'hôte |
| Test 9 | Tester certaines opérations sensibles et examiner les informations Seccomp |
| Test 10 | Comparer les performances PostgreSQL avec `pgbench` |

Les scripts de test sont dans `tests/`. Les résultats bruts sont conservés dans les dossiers `resultats/` et `comparaison/`.

## Résumé des observations

Les essais mettent en évidence des différences entre les runtimes :

- **Isolation / visibilité** : avec gVisor, l'environnement exposé au workload présente une vue noyau simulée et des informations système différentes de celles du runtime standard.
- **Opérations sensibles** : certaines interfaces et opérations, notamment l'accès à `/proc/kallsyms` et le montage de systèmes de fichiers, sont restreintes ou indisponibles dans les essais.
- **Démarrage** : les essais gVisor ont présenté une variabilité importante. Les mesures doivent être interprétées avec prudence et en privilégiant la médiane ainsi que les essais reproductibles.
- **CPU / appels système** : les tests suggèrent un coût significatif pour les workloads fortement dépendants des appels système.
- **I/O et fichiers** : les résultats montrent des différences de débit et de temps selon le runtime, la taille des blocs et le type d'opération.
- **Réseau** : les essais HTTP ont montré un débit nettement plus faible dans le test gVisor que dans le test runc sur cet environnement.
- **Mémoire** : les processus et composants associés à gVisor entraînent une empreinte mémoire supplémentaire observée sur l'hôte.
- **PostgreSQL** : les mesures pgbench ont montré une différence de débit importante entre les deux configurations testées.

Les chiffres détaillés et les sorties des commandes sont dans les fichiers de résultats. Ils doivent être analysés avec les limites de ce laboratoire : VM de ressources limitées, bruit de mesure, caches, état du cluster et temps de réponse de l'API Kubernetes.

## Lancer les scripts

Les scripts prennent généralement le nom du Pod et le dossier de résultats comme arguments. Exemple :

```bash
bash tests/test5-cpu.sh <nom-du-pod> <dossier-resultats>
bash tests/test6a-blocs.sh <nom-du-pod> <dossier-resultats>
bash tests/test6b-disque.sh <nom-du-pod> <dossier-resultats>
bash tests/test7-reseau.sh <nom-du-pod-nginx> <dossier-resultats>
bash tests/test9-operations.sh <nom-du-pod> <dossier-resultats>
```

Pour les scripts qui ciblent PostgreSQL :

```bash
bash tests/test10-pgbench.sh <nom-du-pod-postgres> <dossier-resultats>
```

Consulter les commentaires d'en-tête de chaque script pour les paramètres et prérequis.

## Reproductibilité et prudence

- Exécuter les tests runc et gVisor dans des conditions aussi proches que possible.
- Répéter les essais et privilégier moyenne, médiane, minimum et maximum selon le test.
- Éviter les tests simultanés qui perturbent les mesures.
- Vérifier l'état des nœuds et des Pods avant chaque série.
- Ne pas interpréter les résultats comme une garantie générale de performance ou de sécurité.

## Sécurité du dépôt

**Ne pas versionner le dossier `.vagrant/`** : il contient des données d'état Vagrant et, dans cette archive, des clés privées SSH de VM. Ajouter notamment `.vagrant/` à `.gitignore` avant de publier le dépôt.

Exemple de `.gitignore` :

```gitignore
.vagrant/
```

## Conclusion

Ce laboratoire permet d'étudier concrètement gVisor comme runtime alternatif pour renforcer l'isolation des workloads Kubernetes. Les tests montrent des gains d'isolation dans la visibilité et l'accès à certaines interfaces, avec un coût potentiel en performances et en ressources, particulièrement pour les opérations système et certains workloads applicatifs. Le choix de gVisor doit donc être adapté au profil des applications et aux exigences de sécurité.
