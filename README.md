# NekLab Docker

Docker container for NekLab (https://github.com/eduardomartini/neklab_docker).

Built with 

```docker build -t eduardomartini/neklab . ```  

The current latest version eduardomartini/neklab:3oct25 which can be retrieved directly from DockerHub.

To run, it is recommended to use the aliais 

``` alias neklabdock='docker run --rm=true -it -v $(pwd):/home/neklab/work/ eduardomartini/neklab:3oct25' ```

Note that with the command, a non-persistent machine is created, i.e., changes made to the code are not kept between runs.

If you want to make changes to neklab, use instead

``` alias neklabdock_presistent='docker run --rm=true -it -v $NEKLAB_folder:/home/neklab/neklab -v $(pwd):/home/neklab/work/ eduardomartini/neklab:3oct25' ```

which will use Neklab located at folder $NEKLAB_folder instead.



